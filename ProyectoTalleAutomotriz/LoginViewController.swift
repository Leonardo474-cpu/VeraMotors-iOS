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

        txtContrasena.text = ""

        txtContrasena.isSecureTextEntry = true

        if let boton = txtContrasena.rightView as? UIButton {

            boton.setImage(
                UIImage(systemName: "eye"),
                for: .normal
            )

            boton.accessibilityLabel =
                "Mostrar contraseña"
        }

        cambiarCarga(false)
    }

    private func configurarVisibilidadContrasena() {

        let boton = UIButton(type: .system)

        boton.frame = CGRect(
            x: 0,
            y: 0,
            width: 44,
            height: 44
        )

        boton.tintColor = .systemGray

        boton.setImage(
            UIImage(systemName: "eye"),
            for: .normal
        )

        boton.accessibilityLabel =
            "Mostrar contraseña"

        boton.addTarget(
            self,
            action: #selector(alternarContrasena(_:)),
            for: .touchUpInside
        )

        txtContrasena.rightView = boton

        txtContrasena.rightViewMode = .always
    }

    @objc private func alternarContrasena(
        _ sender: UIButton
    ) {

        let texto = txtContrasena.text

        txtContrasena.isSecureTextEntry.toggle()

        txtContrasena.text = nil

        txtContrasena.text = texto

        let oculta = txtContrasena.isSecureTextEntry

        sender.setImage(
            UIImage(
                systemName: oculta ? "eye" : "eye.slash"
            ),
            for: .normal
        )

        sender.accessibilityLabel = oculta
            ? "Mostrar contraseña"
            : "Ocultar contraseña"
    }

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

        btnAcceder.configuration?.showsActivityIndicator =
            estado

        btnAcceder.configuration?.title =
            estado ? "Ingresando..." : "Iniciar sesión"
    }

    private func intentarIngresar() {

        if cargando {
            return
        }

        let correo = txtCorreo.text?
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            ) ?? ""

        let clave = txtContrasena.text ?? ""

        if correo.isEmpty || clave.isEmpty {

            mostrarAlerta(
                titulo: "Campos incompletos",
                mensaje: "Ingresa tu correo y contraseña."
            )

            return
        }

        if !correo.contains("@") || !correo.contains(".") {

            mostrarAlerta(
                titulo: "Correo inválido",
                mensaje: "Revisa tu correo electrónico."
            )

            return
        }

        if !AuthService.shared.authDisponible {

            mostrarAlerta(
                titulo: "Error de configuración",
                mensaje: "Firebase no está configurado."
            )

            return
        }

        view.endEditing(true)

        Sesion.shared.usuario = nil

        cambiarCarga(true)

        AuthService.shared.iniciarSesion(
            email: correo,
            password: clave
        ) { [weak self] resultado in

            DispatchQueue.main.async {

                guard let self else { return }

                switch resultado {

                case .success:

                    self.validarCliente()

                case .failure(let error):

                    self.cambiarCarga(false)

                    self.txtContrasena.text = ""

                    let errorFirebase = error as NSError

                    let motivo = errorFirebase.localizedFailureReason
                        ?? "Motivo no disponible"

                    let errorInterno = errorFirebase.userInfo[
                        NSUnderlyingErrorKey
                    ] as? NSError

                    let detalleInterno = errorInterno.map {
                        "\($0.domain) - \($0.code)"
                    } ?? "No disponible"

                    self.mostrarAlerta(
                        titulo: "Error de Firebase",
                        mensaje: """
                        Código: \(errorFirebase.code)

                        Dominio: \(errorFirebase.domain)

                        Motivo: \(motivo)

                        Error interno: \(detalleInterno)
                        """
                    )
                }
            }
        }
    }

    private func validarCliente() {

        UsuarioService.shared.obtenerPerfil {
            [weak self] resultado in

            DispatchQueue.main.async {

                guard let self else { return }

                switch resultado {

                case .success(let usuario):

                    if usuario.rol_id != "cliente" {

                        self.rechazarAcceso(
                            mensaje: "Esta aplicación es exclusiva para clientes."
                        )

                        return
                    }

                    Sesion.shared.usuario = usuario

                    self.txtContrasena.text = ""

                    self.cambiarCarga(false)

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
    }

    private func rechazarAcceso(
        mensaje: String
    ) {

        Sesion.shared.usuario = nil

        AuthService.shared.cerrarSesion {
            [weak self] resultado in

            DispatchQueue.main.async {

                guard let self else { return }

                self.cambiarCarga(false)
                self.txtContrasena.text = ""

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

    @objc private func sesionExpirada() {

        txtContrasena.text = ""

        cambiarCarga(false)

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

    func textFieldShouldReturn(
        _ textField: UITextField
    ) -> Bool {

        if cargando {
            return false
        }

        if textField == txtCorreo {

            txtContrasena.becomeFirstResponder()

        } else {

            intentarIngresar()
        }

        return true
    }
}
