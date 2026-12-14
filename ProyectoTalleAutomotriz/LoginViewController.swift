import UIKit

class LoginViewController: UIViewController {

    @IBOutlet weak var txtCorreo: UITextField!
    @IBOutlet weak var txtContrasena: UITextField!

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

        let tap = UITapGestureRecognizer(
            target: self,
            action: #selector(cerrarTeclado)
        )

        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        txtContrasena.text = ""
    }

    @IBAction func btnIngresar(_ sender: UIButton) {
        intentarIngresar()
    }

    @objc private func cerrarTeclado() {
        view.endEditing(true)
    }

    private func intentarIngresar() {

        if cargando {
            return
        }

        let correo = txtCorreo.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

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
        cargando = true

        AuthService.shared.iniciarSesion(
            email: correo,
            password: clave
        ) { [weak self] resultado in

            DispatchQueue.main.async {
                guard let self else { return }

                switch resultado {

                case .success:
                    self.validarCliente()

                case .failure:
                    self.cargando = false

                    self.mostrarAlerta(
                        titulo: "No se pudo ingresar",
                        mensaje: "Verifica tus credenciales o tu conexión a internet."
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

                    self.cargando = false
                    self.txtContrasena.text = ""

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

    private func rechazarAcceso(mensaje: String) {

        Sesion.shared.usuario = nil

        AuthService.shared.cerrarSesion {
            [weak self] resultado in

            DispatchQueue.main.async {
                guard let self else { return }

                self.cargando = false
                self.txtContrasena.text = ""

                switch resultado {

                case .success:
                    self.mostrarAlerta(
                        titulo: "Acceso denegado",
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
}

extension LoginViewController: UITextFieldDelegate {

    func textFieldShouldReturn(
        _ textField: UITextField
    ) -> Bool {

        if textField == txtCorreo {
            txtContrasena.becomeFirstResponder()
        } else {
            intentarIngresar()
        }

        return true
    }
}
