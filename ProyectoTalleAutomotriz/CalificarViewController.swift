import UIKit

class CalificarViewController: UIViewController {

    var orden: Orden?

    var calificacionExistente: Calificacion?

    private var estrellas = 0

    private var enviando = false

    private var soloLectura = false

    @IBOutlet var btnEstrellas: [UIButton]!

    @IBOutlet weak var txtComentario: UITextView!

    @IBOutlet weak var lblCalificacion: UILabel!

    @IBOutlet weak var lblServicio: UILabel!

    @IBOutlet weak var lblFechaCalificacion: UILabel!

    @IBOutlet weak var lblIndicacion: UILabel!

    @IBOutlet weak var btnEnviarCalificacion: UIButton!

    override func viewDidLoad() {

        super.viewDidLoad()

        title = "Calificar atención"

        lblFechaCalificacion.isHidden = true

        guard let orden,
              orden.estado_actual == .entregado else {

            mostrarServicioNoDisponible()

            return
        }

        lblServicio.text = """
        \(orden.nombreVehiculo)
        \(orden.codigo_ods) · \(orden.vehiculo.placa)
        Servicio entregado
        """

        if let calificacionExistente {

            mostrarCalificacion(
                calificacionExistente
            )

        } else {

            txtComentario.text = ""

            lblIndicacion.text =
                "Opcional · Máximo 2000 caracteres."

            pintarEstrellas()
        }
    }

    private func mostrarServicioNoDisponible() {

        soloLectura = true

        lblServicio.text =
            "Servicio no disponible para calificar."

        lblCalificacion.text =
            "Calificación no disponible"

        txtComentario.text = ""

        txtComentario.isEditable = false

        btnEnviarCalificacion.isEnabled = false

        for boton in btnEstrellas {

            boton.isEnabled = false
        }
    }

    // MARK: - Estrellas

    @IBAction func btnEstella(
        _ sender: UIButton
    ) {

        if enviando || soloLectura {
            return
        }

        guard (1...5).contains(sender.tag) else {
            return
        }

        estrellas = sender.tag

        pintarEstrellas()
    }

    private func pintarEstrellas() {

        let opciones = [

            "Selecciona una calificación",
            "Muy mala",
            "Mala",
            "Regular",
            "Buena",
            "Excelente"
        ]

        for boton in btnEstrellas {

            let seleccionada =
                boton.tag <= estrellas

            boton.configuration?.image = UIImage(
                systemName: seleccionada
                    ? "star.fill"
                    : "star"
            )

            boton.configuration?
                .preferredSymbolConfigurationForImage =
                    UIImage.SymbolConfiguration(
                        pointSize: 26
                    )

            boton.configuration?
                .baseForegroundColor = .systemOrange

            boton.accessibilityLabel =
                "\(boton.tag) de 5 estrellas"

            boton.accessibilityTraits =
                boton.tag == estrellas
                    ? [.button, .selected]
                    : .button
        }

        lblCalificacion.text =
            opciones[estrellas]
    }

    // MARK: - Registro

    @IBAction func btnEnviar(
        _ sender: UIButton
    ) {

        if enviando || soloLectura {
            return
        }

        guard let orden,
              orden.estado_actual == .entregado else {

            return
        }

        guard (1...5).contains(estrellas) else {

            mostrarAlerta(
                titulo: "Dato faltante",
                mensaje: "Selecciona una calificación."
            )

            return
        }

        let comentario = (txtComentario.text ?? "")
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        if comentario.unicodeScalars.count > 2000 {

            mostrarAlerta(
                titulo: "Comentario demasiado largo",
                mensaje: "El comentario debe tener como máximo 2000 caracteres."
            )

            return
        }

        let solicitud = SolicitudCalificacion(
            ods_id: orden.id,
            puntuacion: estrellas,
            comentario: comentario.isEmpty
                ? nil
                : comentario
        )

        confirmarEnvio(solicitud)
    }

    private func confirmarEnvio(
        _ solicitud: SolicitudCalificacion
    ) {

        let alerta = UIAlertController(
            title: "Enviar calificación",
            message: "Tu calificación no podrá modificarse después de enviarla. ¿Deseas continuar?",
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
                title: "Enviar",
                style: .default
            ) { [weak self] _ in

                self?.registrarCalificacion(
                    solicitud
                )
            }
        )

        present(alerta, animated: true)
    }

    private func registrarCalificacion(
        _ solicitud: SolicitudCalificacion
    ) {

        guard !enviando,
              !soloLectura,
              Sesion.shared.usuario != nil else {

            return
        }

        view.endEditing(true)

        cambiarCarga(true)

        let identificador =
            Sesion.shared.identificador

        CalificacionService.shared.registrar(
            solicitud: solicitud
        ) { [weak self] resultado in

            guard let self,
                  identificador ==
                    Sesion.shared.identificador else {

                return
            }

            switch resultado {

            case .success(let calificacion):

                self.cambiarCarga(false)

                self.mostrarCalificacion(
                    calificacion
                )

                self.mostrarAlerta(
                    titulo: "¡Gracias!",
                    mensaje: "Tu calificación fue registrada correctamente."
                )

            case .failure(let error):

                self.cambiarCarga(false)

                self.procesarError(
                    error,
                    identificador: identificador
                )
            }
        }
    }

    private func cambiarCarga(
        _ estado: Bool
    ) {

        enviando = estado

        txtComentario.isEditable =
            !estado && !soloLectura

        btnEnviarCalificacion.isEnabled =
            !estado && !soloLectura

        for boton in btnEstrellas {

            boton.isEnabled =
                !estado && !soloLectura
        }

        navigationItem.hidesBackButton = estado

        navigationController?
            .interactivePopGestureRecognizer?
            .isEnabled = !estado

        btnEnviarCalificacion.configuration?
            .showsActivityIndicator = estado

        btnEnviarCalificacion.configuration?.title =
            estado
                ? "Enviando..."
                : "Enviar calificación"
    }

    // MARK: - Calificación existente

    private func mostrarCalificacion(
        _ calificacion: Calificacion
    ) {

        calificacionExistente = calificacion

        soloLectura = true

        estrellas = max(
            0,
            min(5, calificacion.puntuacion)
        )

        pintarEstrellas()

        title = "Mi calificación"

        txtComentario.text =
            calificacion.comentario
                ?? "Sin comentario"

        txtComentario.isEditable = false

        lblIndicacion.text =
            "Tu comentario registrado."

        lblFechaCalificacion.isHidden = false

        lblFechaCalificacion.text =
            "Calificado: \(calificacion.fechaTexto)"

        lblCalificacion.text =
            "\(estrellas) de 5 · \(lblCalificacion.text ?? "")"

        for boton in btnEstrellas {

            boton.isEnabled = false
        }

        btnEnviarCalificacion.configuration?
            .showsActivityIndicator = false

        btnEnviarCalificacion.configuration?.title =
            "Calificación registrada"

        btnEnviarCalificacion.isEnabled = false
    }

    // MARK: - Errores

    private func procesarError(
        _ error: Error,
        identificador: UUID
    ) {

        if let errorAPI = error as? APIError,
           case .mensajeServidor(let mensaje) = errorAPI,
           mensaje == "La orden de servicio ya fue calificada" {

            recuperarCalificacion(
                identificador: identificador
            )

            return
        }

        mostrarAlerta(
            titulo: "No se pudo enviar",
            mensaje: error.localizedDescription
        )
    }

    private func recuperarCalificacion(
        identificador: UUID
    ) {

        guard let orden else {
            return
        }

        cambiarCarga(true)

        CalificacionService.shared.obtenerDetalle(
            id: orden.id
        ) { [weak self] resultado in

            guard let self,
                  identificador ==
                    Sesion.shared.identificador else {

                return
            }

            self.cambiarCarga(false)

            switch resultado {

            case .success(let calificacion):

                if let calificacion {

                    self.mostrarCalificacion(
                        calificacion
                    )

                    self.mostrarAlerta(
                        titulo: "Servicio ya calificado",
                        mensaje: "Esta orden ya tiene una calificación registrada."
                    )

                } else {

                    self.bloquearRegistro()

                    self.mostrarAlerta(
                        titulo: "Servicio ya calificado",
                        mensaje: "Regresa al historial y vuelve a consultar el servicio."
                    )
                }

            case .failure:

                self.bloquearRegistro()

                self.mostrarAlerta(
                    titulo: "Servicio ya calificado",
                    mensaje: "No se pudo consultar la calificación existente. Regresa al historial e inténtalo nuevamente."
                )
            }
        }
    }

    private func bloquearRegistro() {

        soloLectura = true

        txtComentario.isEditable = false

        for boton in btnEstrellas {

            boton.isEnabled = false
        }

        btnEnviarCalificacion.isEnabled = false

        btnEnviarCalificacion.configuration?.title =
            "Registro no disponible"
    }
}
