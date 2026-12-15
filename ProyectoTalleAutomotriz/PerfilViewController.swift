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

    // MARK: - Perfil

    private func mostrarPerfilBasico() {
        let usuario = Sesion.shared.usuario

        lblCuenta.text = usuario?.nombre ?? "Mi cuenta"
        lblNombre.text = usuario?.nombre ?? "No disponible"
        lblCorreo.text = usuario?.email ?? "No disponible"

        lblNombreTitulo.text = "Nombre completo"
        lblTipoPersona.text = "Cuenta de cliente"
        lblDocumento.text = "No disponible"
        lblTelefono.text = "No disponible"
        lblDireccion.text = "No disponible"

        lblEstadoPerfil.isHidden = true
    }

    @IBAction func btnActualizarDatos(_ sender: UIButton) {
        cargarPerfil()
    }

    private func cargarPerfil() {
        guard !cargandoPerfil,
              !cambiandoContrasena,
              Sesion.shared.usuario != nil else {
            return
        }

        cambiarCargaPerfil(true)

        mostrarEstadoPerfil(
            "Consultando información de tu cuenta...",
            color: .systemGray
        )

        let identificador = Sesion.shared.identificador

        UsuarioService.shared.obtenerPerfilCliente { [weak self] resultado in
            guard let self else { return }

            self.cambiarCargaPerfil(false)

            guard identificador == Sesion.shared.identificador else {
                return
            }

            switch resultado {
            case .success(let perfil):
                self.mostrarPerfilCliente(perfil)

            case .failure(let error):
                self.mostrarPerfilBasico()

                self.mostrarEstadoPerfil(
                    error.localizedDescription,
                    color: .systemRed
                )
            }
        }
    }

    private func cambiarCargaPerfil(_ estado: Bool) {
        cargandoPerfil = estado
        btnActualizarPerfil.isEnabled = !estado
        btnActualizarPerfil.configuration?.showsActivityIndicator = estado
    }

    private func mostrarEstadoPerfil(_ mensaje: String, color: UIColor) {
        lblEstadoPerfil.isHidden = false
        lblEstadoPerfil.text = mensaje
        lblEstadoPerfil.textColor = color
    }

    private func mostrarPerfilCliente(_ perfil: PerfilCliente) {
        lblCuenta.text = perfil.nombre_razon_social
        lblNombre.text = perfil.nombre_razon_social

        lblTipoPersona.text = perfil.tipoPersonaTexto
        lblDocumento.text = perfil.documento_identidad

        lblCorreo.text = perfil.email ?? "No registrado"
        lblTelefono.text = perfil.telefono ?? "No registrado"
        lblDireccion.text = perfil.direccion_ubigeo ?? "No registrada"

        lblNombreTitulo.text = perfil.tipo_persona == "JURIDICA"
            ? "Razón social"
            : "Nombre completo"

        lblEstadoPerfil.isHidden = true
    }

    // MARK: - Cerrar sesión

    @IBAction func btnCerrarSesion(_ sender: UIButton) {
        guard !cambiandoContrasena else { return }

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

        AuthService.shared.cerrarSesion { [weak self] resultado in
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
        view.window?.rootViewController?.dismiss(animated: true)
    }

    // MARK: - Cambio de contraseña

    @IBAction func btnCambiarContrasena(_ sender: UIButton) {
        guard !cambiandoContrasena else { return }

        mostrarFormularioContrasena()
    }

    private func mostrarFormularioContrasena() {
        let alerta = UIAlertController(
            title: "Cambiar contraseña",
            message: "Ingresa tu contraseña actual y una nueva contraseña de al menos 6 caracteres.",
            preferredStyle: .alert
        )

        agregarCampoContrasena(
            a: alerta,
            placeholder: "Contraseña actual",
            tipo: .password
        )

        agregarCampoContrasena(
            a: alerta,
            placeholder: "Nueva contraseña",
            tipo: .newPassword
        )

        agregarCampoContrasena(
            a: alerta,
            placeholder: "Confirmar contraseña",
            tipo: .newPassword
        )

        alerta.addAction(UIAlertAction(
            title: "Cancelar",
            style: .cancel
        ))

        alerta.addAction(UIAlertAction(
            title: "Guardar",
            style: .default
        ) { [weak self, weak alerta] _ in
            guard let self,
                  let campos = alerta?.textFields,
                  campos.count == 3 else {
                return
            }

            self.validarContrasena(
                actual: campos[0].text ?? "",
                nueva: campos[1].text ?? "",
                confirmacion: campos[2].text ?? ""
            )
        })

        present(alerta, animated: true)
    }

    private func agregarCampoContrasena(
        a alerta: UIAlertController,
        placeholder: String,
        tipo: UITextContentType
    ) {
        alerta.addTextField { campo in
            campo.placeholder = placeholder
            campo.isSecureTextEntry = true
            campo.textContentType = tipo
            campo.autocorrectionType = .no
            campo.autocapitalizationType = .none
        }
    }

    private func validarContrasena(
        actual: String,
        nueva: String,
        confirmacion: String
    ) {
        let error = errorContrasena(
            actual: actual,
            nueva: nueva,
            confirmacion: confirmacion
        )

        if let error {
            mostrarErrorContrasena(error)
            return
        }

        cambiarContrasena(actual: actual, nueva: nueva)
    }

    private func errorContrasena(
        actual: String,
        nueva: String,
        confirmacion: String
    ) -> String? {
        if actual.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Ingresa tu contraseña actual."
        }

        if actual.unicodeScalars.count > 4096 {
            return "La contraseña actual no puede superar los 4096 caracteres."
        }

        if nueva.isEmpty || confirmacion.isEmpty {
            return "Completa todos los campos."
        }

        if !(6...128).contains(nueva.unicodeScalars.count) {
            return "La contraseña debe tener entre 6 y 128 caracteres."
        }

        if nueva.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "La contraseña no puede contener únicamente espacios."
        }

        if nueva.utf8.elementsEqual(actual.utf8) {
            return "La nueva contraseña debe ser diferente de la actual."
        }

        if !nueva.utf8.elementsEqual(confirmacion.utf8) {
            return "Las contraseñas nuevas no coinciden."
        }

        return nil
    }

    private func mostrarErrorContrasena(_ mensaje: String) {
        let alerta = UIAlertController(
            title: "Revisa tu contraseña",
            message: mensaje,
            preferredStyle: .alert
        )

        alerta.addAction(UIAlertAction(
            title: "Cancelar",
            style: .cancel
        ))

        alerta.addAction(UIAlertAction(
            title: "Volver a intentar",
            style: .default
        ) { [weak self] _ in
            self?.mostrarFormularioContrasena()
        })

        present(alerta, animated: true)
    }

    private func cambiarContrasena(actual: String, nueva: String) {
        guard !cambiandoContrasena,
              Sesion.shared.usuario != nil else {
            return
        }

        cambiandoContrasena = true

        let identificador = Sesion.shared.identificador

        let carga = UIAlertController(
            title: "Actualizando contraseña",
            message: "Estamos procesando tu solicitud...",
            preferredStyle: .alert
        )

        present(carga, animated: true) { [weak self] in
            guard let self else { return }

            guard identificador == Sesion.shared.identificador else {
                self.cambiandoContrasena = false
                carga.dismiss(animated: true)
                return
            }

            UsuarioService.shared.cambiarContrasena(
                actual: actual,
                nueva: nueva
            ) { [weak self] resultado in
                guard let self else { return }

                carga.dismiss(animated: true) {
                    self.cambiandoContrasena = false

                    guard identificador == Sesion.shared.identificador,
                          self.viewIfLoaded?.window != nil else {
                        return
                    }

                    switch resultado {
                    case .success(let respuesta):
                        self.mostrarCambioExitoso(respuesta)

                    case .failure(let error):
                        self.procesarErrorContrasena(error)
                    }
                }
            }
        }
    }

    private func procesarErrorContrasena(_ error: Error) {
        if let errorAPI = error as? APIError,
           case .sesionInvalida = errorAPI {
            return
        }

        mostrarErrorContrasena(error.localizedDescription)
    }

    private func mostrarCambioExitoso(
        _ respuesta: RespuestaCambioContrasena
    ) {
        let identificador = Sesion.shared.identificador

        var mensaje = respuesta.mensaje

        if respuesta.requiere_nuevo_login {
            mensaje += "\n\nInicia sesión nuevamente con tu nueva contraseña."
            cambiandoContrasena = true
        }

        let alerta = UIAlertController(
            title: "Contraseña actualizada",
            message: mensaje,
            preferredStyle: .alert
        )

        alerta.addAction(UIAlertAction(
            title: "Aceptar",
            style: .default
        ) { [weak self] _ in
            guard let self,
                  identificador == Sesion.shared.identificador else {
                return
            }

            if respuesta.requiere_nuevo_login {
                self.cerrarSesionPorCambio()
            }
        })

        present(alerta, animated: true)
    }

    private func cerrarSesionPorCambio() {
        Sesion.shared.usuario = nil

        AuthService.shared.cerrarSesion { [weak self] _ in
            DispatchQueue.main.async {
                guard let self else { return }

                self.cambiandoContrasena = false
                self.volverAlLogin()
            }
        }
    }
}
