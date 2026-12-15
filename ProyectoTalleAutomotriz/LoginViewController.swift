import UIKit

class LoginViewController: UIViewController {

    @IBOutlet weak var txtCorreo: UITextField!
    @IBOutlet weak var txtContrasena: UITextField!
    @IBOutlet weak var btnAcceder: UIButton!

    private var cargando = false

    override func viewDidLoad() {
        super.viewDidLoad()

        txtCorreo.delegate = self
        txtContrasena.delegate = self

        txtCorreo.keyboardType = .emailAddress
        txtCorreo.autocapitalizationType = .none
        txtCorreo.autocorrectionType = .no
        txtCorreo.textContentType = .username

        txtContrasena.isSecureTextEntry = true
        txtContrasena.textContentType = .password

        configurarVisibilidadContrasena()

        let tap = UITapGestureRecognizer(
            target: self,
            action: #selector(cerrarTeclado)
        )

        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(sesionExpirada),
            name: .sesionExpirada,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        limpiarContrasena()
        cambiarCarga(false)
    }

    // MARK: - Visibilidad de contraseña

    private func configurarVisibilidadContrasena() {
        let boton = UIButton(type: .system)

        boton.frame = CGRect(
            x: 0,
            y: 0,
            width: 44,
            height: 44
        )

        boton.tintColor = .systemGray

        boton.addTarget(
            self,
            action: #selector(alternarContrasena(_:)),
            for: .touchUpInside
        )

        txtContrasena.rightView = boton
        txtContrasena.rightViewMode = .always

        actualizarIconoContrasena()
    }

    private func actualizarIconoContrasena() {
        guard let boton = txtContrasena.rightView as? UIButton else {
            return
        }

        let oculta = txtContrasena.isSecureTextEntry

        boton.setImage(
            UIImage(systemName: oculta ? "eye" : "eye.slash"),
            for: .normal
        )

        boton.accessibilityLabel = oculta
            ? "Mostrar contraseña"
            : "Ocultar contraseña"
    }

    @objc private func alternarContrasena(_ sender: UIButton) {
        guard !cargando else { return }

        let texto = txtContrasena.text

        txtContrasena.isSecureTextEntry.toggle()
        txtContrasena.text = nil
        txtContrasena.text = texto

        actualizarIconoContrasena()
    }

    private func limpiarContrasena() {
        txtContrasena.text = ""
        txtContrasena.isSecureTextEntry = true

        actualizarIconoContrasena()
    }

    // MARK: - Inicio de sesión

    @IBAction func btnIngresar(_ sender: UIButton) {
        intentarIngresar()
    }

    @objc private func cerrarTeclado() {
        view.endEditing(true)
    }

    private func cambiarCarga(_ estado: Bool) {
        cargando = estado

        btnAcceder.isEnabled = !estado
        txtCorreo.isEnabled = !estado
        txtContrasena.isEnabled = !estado

        txtContrasena.rightView?.isUserInteractionEnabled = !estado

        btnAcceder.configuration?.showsActivityIndicator = estado

        btnAcceder.configuration?.title = estado
            ? "Ingresando..."
            : "Iniciar sesión"
    }

    private func intentarIngresar() {
        guard !cargando else { return }

        let correo = (txtCorreo.text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let clave = txtContrasena.text ?? ""

        guard !correo.isEmpty, !clave.isEmpty else {
            mostrarAlerta(
                titulo: "Campos incompletos",
                mensaje: "Ingresa tu correo y contraseña."
            )
            return
        }

        guard correo.contains("@"), correo.contains(".") else {
            mostrarAlerta(
                titulo: "Correo inválido",
                mensaje: "Revisa tu correo electrónico."
            )
            return
        }

        guard AuthService.shared.authDisponible else {
            mostrarAlerta(
                titulo: "Error de configuración",
                mensaje: "El servicio de autenticación no está disponible."
            )
            return
        }

        cerrarTeclado()

        Sesion.shared.usuario = nil
        cambiarCarga(true)

        let identificador = Sesion.shared.identificador

        AuthService.shared.iniciarSesion(
            email: correo,
            password: clave
        ) { [weak self] resultado in
            DispatchQueue.main.async {
                guard let self,
                      identificador == Sesion.shared.identificador else {
                    return
                }

                switch resultado {
                case .success:
                    self.validarCliente(identificador: identificador)

                case .failure(let error):
                    self.finalizarIngreso()

                    self.mostrarAlerta(
                        titulo: "No se pudo ingresar",
                        mensaje: AuthService.shared.mensajeInicioSesion(error)
                    )
                }
            }
        }
    }

    private func validarCliente(identificador: UUID) {
        UsuarioService.shared.obtenerPerfil { [weak self] resultado in
            guard let self,
                  identificador == Sesion.shared.identificador else {
                return
            }

            switch resultado {
            case .success(let usuario):
                guard usuario.rol_id == "cliente" else {
                    self.rechazarAcceso(
                        mensaje: "Esta aplicación es exclusiva para clientes."
                    )
                    return
                }

                Sesion.shared.usuario = usuario

                self.finalizarIngreso()

                self.performSegue(
                    withIdentifier: "irAPrincipal",
                    sender: nil
                )

            case .failure(let error):
                self.rechazarAcceso(
                    mensaje: error.localizedDescription
                )
            }
        }
    }

    private func finalizarIngreso() {
        limpiarContrasena()
        cambiarCarga(false)
    }

    private func rechazarAcceso(mensaje: String) {
        Sesion.shared.usuario = nil

        let identificador = Sesion.shared.identificador

        AuthService.shared.cerrarSesion { [weak self] resultado in
            DispatchQueue.main.async {
                guard let self,
                      identificador == Sesion.shared.identificador else {
                    return
                }

                self.finalizarIngreso()

                switch resultado {
                case .success:
                    self.mostrarAlerta(
                        titulo: "No se pudo ingresar",
                        mensaje: mensaje
                    )

                case .failure:
                    self.mostrarAlerta(
                        titulo: "Error de sesión",
                        mensaje: "No se pudo cerrar la sesión. Inténtalo nuevamente."
                    )
                }
            }
        }
    }

    // MARK: - Sesión expirada

    @objc private func sesionExpirada() {
        finalizarIngreso()

        let mostrarAviso = { [weak self] in
            self?.mostrarAlerta(
                titulo: "Sesión expirada",
                mensaje: "Por seguridad, debes iniciar sesión nuevamente."
            )
        }

        if presentedViewController != nil {
            dismiss(animated: false) {
                mostrarAviso()
            }
        } else {
            mostrarAviso()
        }
    }
}

extension LoginViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        guard !cargando else { return false }

        if textField == txtCorreo {
            txtContrasena.becomeFirstResponder()
        } else {
            intentarIngresar()
        }

        return true
    }
}
