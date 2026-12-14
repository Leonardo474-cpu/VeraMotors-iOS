import UIKit

class PerfilViewController: UIViewController {

    @IBOutlet weak var lblCuenta: UILabel!
    @IBOutlet weak var lblNombre: UILabel!
    @IBOutlet weak var lblCorreo: UILabel!
    @IBOutlet weak var lblTelefono: UILabel!
    @IBOutlet weak var lblTipoPersona: UILabel!
    @IBOutlet weak var lblDocumento: UILabel!
    @IBOutlet weak var lblDireccion: UILabel!
    @IBOutlet weak var lblNombreTitulo: UILabel!
    @IBOutlet weak var lblEstadoPerfil: UILabel!
    @IBOutlet weak var btnActualizarPerfil: UIButton!

    private var cambiandoContrasena = false
    private var cargandoPerfil = false

    override func viewDidLoad() {

        super.viewDidLoad()

        mostrarPerfilBasico()
    }

    override func viewWillAppear(_ animated: Bool) {

        super.viewWillAppear(animated)

        cargarPerfil()
    }

    private func mostrarPerfilBasico() {

        let usuario = Sesion.shared.usuario

        lblCuenta.text =
            usuario?.nombre ?? "Mi cuenta"

        lblNombre.text =
            usuario?.nombre ?? "No disponible"

        lblCorreo.text =
            usuario?.email ?? "No disponible"

        lblNombreTitulo.text = "Nombre completo"

        lblTipoPersona.text = "Cuenta de cliente"

        lblDocumento.text = "No disponible"

        lblTelefono.text = "No disponible"

        lblDireccion.text = "No disponible"

        lblEstadoPerfil.isHidden = true
    }

    @IBAction func btnActualizarDatos(
        _ sender: UIButton
    ) {

        cargarPerfil()
    }

    private func cargarPerfil() {

        if cargandoPerfil || cambiandoContrasena {
            return
        }

        guard Sesion.shared.usuario != nil else {
            return
        }

        cargandoPerfil = true

        btnActualizarPerfil.isEnabled = false

        btnActualizarPerfil.configuration?
            .showsActivityIndicator = true

        lblEstadoPerfil.isHidden = false

        lblEstadoPerfil.text =
            "Consultando información de tu cuenta..."

        lblEstadoPerfil.textColor = .systemGray

        let identificador =
            Sesion.shared.identificador

        UsuarioService.shared.obtenerPerfilCliente {
            [weak self] resultado in

            guard let self else {
                return
            }

            self.cargandoPerfil = false

            self.btnActualizarPerfil.isEnabled = true

            self.btnActualizarPerfil.configuration?
                .showsActivityIndicator = false

            guard identificador ==
                Sesion.shared.identificador else {

                return
            }

            switch resultado {

            case .success(let perfil):

                self.mostrarPerfilCliente(perfil)

            case .failure(let error):

                self.mostrarPerfilBasico()

                self.lblEstadoPerfil.isHidden = false

                self.lblEstadoPerfil.text =
                    error.localizedDescription

                self.lblEstadoPerfil.textColor =
                    .systemRed
            }
        }
    }

    private func mostrarPerfilCliente(
        _ perfil: PerfilCliente
    ) {

        lblCuenta.text =
            perfil.nombre_razon_social

        lblNombre.text =
            perfil.nombre_razon_social

        lblTipoPersona.text =
            perfil.tipoPersonaTexto

        lblDocumento.text =
            perfil.documento_identidad

        lblCorreo.text =
            perfil.email ?? "No registrado"

        lblTelefono.text =
            perfil.telefono ?? "No registrado"

        lblDireccion.text =
            perfil.direccion_ubigeo ?? "No registrada"

        if perfil.tipo_persona == "JURIDICA" {

            lblNombreTitulo.text = "Razón social"

        } else {

            lblNombreTitulo.text = "Nombre completo"
        }

        lblEstadoPerfil.isHidden = true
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

        if actual.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty {

            mostrarErrorContrasena(
                "Ingresa tu contraseña actual."
            )

            return
        }

        if actual.unicodeScalars.count > 4096 {

            mostrarErrorContrasena(
                "La contraseña actual no puede superar los 4096 caracteres."
            )

            return
        }

        if nueva.isEmpty || confirmacion.isEmpty {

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

        if nueva.utf8.elementsEqual(actual.utf8) {

            mostrarErrorContrasena(
                "La nueva contraseña debe ser diferente de la actual."
            )

            return
        }

        if !nueva.utf8.elementsEqual(confirmacion.utf8) {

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

        if let errorAPI = error as? APIError,
           case .sesionInvalida = errorAPI {

            return
        }

        mostrarErrorContrasena(
            error.localizedDescription
        )
    }

    private func mostrarCambioExitoso(
        _ respuesta: RespuestaCambioContrasena
    ) {

        let identificador =
            Sesion.shared.identificador

        var mensaje = respuesta.mensaje

        if respuesta.requiere_nuevo_login {

            mensaje +=
                "\n\nInicia sesión nuevamente con tu nueva contraseña."

            cambiandoContrasena = true
        }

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

                guard let self,
                      identificador ==
                        Sesion.shared.identificador else {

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
