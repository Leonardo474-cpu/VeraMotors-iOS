import UIKit

class PerfilViewController: UIViewController {

    @IBOutlet weak var lblCuenta: UILabel!
    @IBOutlet weak var lblNombre: UILabel!
    @IBOutlet weak var lblCorreo: UILabel!

    private var cambiandoContrasena = false

    override func viewDidLoad() {
        super.viewDidLoad()
        mostrarPerfil()
    }

    private func mostrarPerfil() {

        guard let usuario = Sesion.shared.usuario else {
            lblCuenta.text = "Mi cuenta"
            lblNombre.text = "No disponible"
            lblCorreo.text = "No disponible"
            return
        }

        lblCuenta.text = usuario.nombre
        lblNombre.text = usuario.nombre
        lblCorreo.text = usuario.email
    }

    @IBAction func btnCerrarSesion(_ sender: UIButton) {

        if cambiandoContrasena {
            return
        }

        let alerta = UIAlertController(
            title: "Cerrar sesión",
            message: "¿Seguro que quieres salir de tu cuenta?",
            preferredStyle: .alert
        )

        alerta.addAction(UIAlertAction(
            title: "Cancelar",
            style: .cancel
        ))

        alerta.addAction(UIAlertAction(
            title: "Cerrar sesión",
            style: .destructive
        ) { [weak self] _ in
            self?.cerrarSesion()
        })

        present(alerta, animated: true)
    }

    private func cerrarSesion() {

        guard AuthService.shared.authDisponible else {
            Sesion.shared.usuario = nil
            volverAlLogin()
            return
        }

        AuthService.shared.cerrarSesion {
            [weak self] resultado in

            DispatchQueue.main.async {
                guard let self else { return }

                switch resultado {

                case .success:
                    Sesion.shared.usuario = nil
                    self.volverAlLogin()

                case .failure:
                    self.mostrarAlerta(
                        titulo: "Error",
                        mensaje: "No se pudo cerrar la sesión."
                    )
                }
            }
        }
    }

    private func volverAlLogin() {

        view.window?.rootViewController?.dismiss(
            animated: true
        )
    }

    // MARK: - Cambio de contraseña

    @IBAction func btnCambiarContrasena(
        _ sender: UIButton
    ) {

        if cambiandoContrasena {
            return
        }

        mostrarFormularioContrasena()
    }

    private func mostrarFormularioContrasena() {

        let alerta = UIAlertController(
            title: "Cambiar contraseña",
            message: """
            Ingresa tu contraseña actual y una nueva contraseña de al menos 6 caracteres.
            """,
            preferredStyle: .alert
        )

        alerta.addTextField { campo in

            campo.placeholder = "Contraseña actual"
            campo.isSecureTextEntry = true
            campo.textContentType = .password
            campo.autocorrectionType = .no
            campo.autocapitalizationType = .none
        }

        alerta.addTextField { campo in

            campo.placeholder = "Nueva contraseña"
            campo.isSecureTextEntry = true
            campo.textContentType = .newPassword
            campo.autocorrectionType = .no
            campo.autocapitalizationType = .none
        }

        alerta.addTextField { campo in

            campo.placeholder = "Confirmar contraseña"
            campo.isSecureTextEntry = true
            campo.textContentType = .newPassword
            campo.autocorrectionType = .no
            campo.autocapitalizationType = .none
        }

        alerta.addAction(
            UIAlertAction(
                title: "Cancelar",
                style: .cancel
            )
        )

        alerta.addAction(
            UIAlertAction(
                title: "Guardar",
                style: .default
            ) { [weak self, weak alerta] _ in

                guard let self,
                      let campos = alerta?.textFields,
                      campos.count == 3 else {

                    return
                }

                let actual = campos[0].text ?? ""
                let nueva = campos[1].text ?? ""
                let confirmacion = campos[2].text ?? ""

                self.validarContrasena(
                    actual: actual,
                    nueva: nueva,
                    confirmacion: confirmacion
                )
            }
        )

        present(alerta, animated: true)
    }

    private func validarContrasena(
        actual: String,
        nueva: String,
        confirmacion: String
    ) {

        if actual.isEmpty ||
           nueva.isEmpty ||
           confirmacion.isEmpty {

            mostrarErrorContrasena(
                "Completa todos los campos."
            )

            return
        }

        if nueva.unicodeScalars.count < 6 ||
           nueva.unicodeScalars.count > 128 {

            mostrarErrorContrasena(
                "La contraseña debe tener entre 6 y 128 caracteres."
            )

            return
        }

        if nueva.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty {

            mostrarErrorContrasena(
                "La contraseña no puede contener únicamente espacios."
            )

            return
        }

        if nueva == actual {

            mostrarErrorContrasena(
                "La nueva contraseña debe ser diferente de la actual."
            )

            return
        }

        if nueva != confirmacion {

            mostrarErrorContrasena(
                "Las contraseñas nuevas no coinciden."
            )

            return
        }

        cambiarContrasena(
            actual: actual,
            nueva: nueva
        )
    }

    private func mostrarErrorContrasena(
        _ mensaje: String
    ) {

        let alerta = UIAlertController(
            title: "Revisa tu contraseña",
            message: mensaje,
            preferredStyle: .alert
        )

        alerta.addAction(
            UIAlertAction(
                title: "Cancelar",
                style: .cancel
            )
        )

        alerta.addAction(
            UIAlertAction(
                title: "Volver a intentar",
                style: .default
            ) { [weak self] _ in

                self?.mostrarFormularioContrasena()
            }
        )

        present(alerta, animated: true)
    }

    private func cambiarContrasena(
        actual: String,
        nueva: String
    ) {

        if cambiandoContrasena {
            return
        }

        guard Sesion.shared.usuario != nil else {
            return
        }

        cambiandoContrasena = true

        let identificador =
            Sesion.shared.identificador

        let carga = UIAlertController(
            title: "Actualizando contraseña",
            message: "Estamos procesando tu solicitud...",
            preferredStyle: .alert
        )

        present(carga, animated: true) { [weak self] in

            guard let self else {
                return
            }

            UsuarioService.shared.cambiarContrasena(
                actual: actual,
                nueva: nueva
            ) { [weak self] resultado in

                guard let self else {
                    return
                }

                carga.dismiss(animated: true) {

                    self.cambiandoContrasena = false

                    guard identificador ==
                        Sesion.shared.identificador,
                        self.viewIfLoaded?.window != nil else {

                        return
                    }

                    switch resultado {

                    case .success(let respuesta):

                        self.mostrarCambioExitoso(
                            respuesta
                        )

                    case .failure(let error):

                        self.procesarErrorContrasena(
                            error
                        )
                    }
                }
            }
        }
    }

    private func procesarErrorContrasena(
        _ error: Error
    ) {

        guard let errorAPI = error as? APIError,
              case .sesionInvalida = errorAPI else {

            mostrarErrorContrasena(
                error.localizedDescription
            )

            return
        }

        let identificador =
            Sesion.shared.identificador

        UsuarioService.shared.obtenerPerfil {
            [weak self] resultado in

            guard let self,
                  identificador ==
                    Sesion.shared.identificador,
                  self.viewIfLoaded?.window != nil else {

                return
            }

            switch resultado {

            case .success(let usuario):

                if usuario.rol_id != "cliente" {

                    Sesion.shared.invalidar()

                    return
                }

                self.mostrarErrorContrasena(
                    "No se pudo verificar tu contraseña actual. Revisa los datos ingresados."
                )

            case .failure(let error):

                self.mostrarAlerta(
                    titulo: "No se pudo verificar",
                    mensaje: error.localizedDescription
                )
            }
        }
    }

    private func mostrarCambioExitoso(
        _ respuesta: RespuestaCambioContrasena
    ) {

        let mensaje = respuesta.requiere_nuevo_login
            ? "Tu contraseña fue actualizada. Inicia sesión nuevamente con tu nueva contraseña."
            : respuesta.mensaje

        let alerta = UIAlertController(
            title: "Contraseña actualizada",
            message: mensaje,
            preferredStyle: .alert
        )

        alerta.addAction(
            UIAlertAction(
                title: "Aceptar",
                style: .default
            ) { [weak self] _ in

                guard let self else {
                    return
                }

                if respuesta.requiere_nuevo_login {

                    self.cerrarSesionPorCambio()
                }
            }
        )

        present(alerta, animated: true)
    }

    private func cerrarSesionPorCambio() {

        Sesion.shared.usuario = nil

        AuthService.shared.cerrarSesion {
            [weak self] _ in

            DispatchQueue.main.async {

                self?.volverAlLogin()
            }
        }
    }
}
