import UIKit

class HistorialViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource {

    @IBOutlet weak var tblHistorial: UITableView!
    @IBOutlet weak var lblResumen: UILabel!
    @IBOutlet weak var vistaVacia: UIView!

    @IBOutlet weak var lblTituloVacio: UILabel!
    @IBOutlet weak var lblMensajeVacio: UILabel!

    private var ordenes: [Orden] = []

    private var calificaciones: [String: Calificacion] = [:]

    private var calificacionesDisponibles = false

    private var cargando = false

    private var consultandoDetalle = false

    override func viewDidLoad() {

        super.viewDidLoad()

        tblHistorial.delegate = self
        tblHistorial.dataSource = self
        tblHistorial.allowsSelection = true

        tblHistorial.rowHeight =
            UITableView.automaticDimension

        tblHistorial.estimatedRowHeight = 90

        let refresh = UIRefreshControl()

        refresh.addTarget(
            self,
            action: #selector(cargarHistorial),
            for: .valueChanged
        )

        tblHistorial.refreshControl = refresh

        navigationItem.rightBarButtonItem =
            UIBarButtonItem(
                barButtonSystemItem: .refresh,
                target: self,
                action: #selector(cargarHistorial)
            )
    }

    override func viewWillAppear(_ animated: Bool) {

        super.viewWillAppear(animated)

        cargarHistorial()
    }

    // MARK: - Consulta

    @objc private func cargarHistorial() {

        if cargando || consultandoDetalle {

            tblHistorial.refreshControl?
                .endRefreshing()

            return
        }

        guard Sesion.shared.usuario != nil else {

            tblHistorial.refreshControl?
                .endRefreshing()

            return
        }

        cargando = true

        ordenes.removeAll()

        calificaciones.removeAll()

        calificacionesDisponibles = false

        tblHistorial.reloadData()

        lblResumen.isHidden = true

        tblHistorial.isHidden = true

        vistaVacia.isHidden = false

        lblTituloVacio.text =
            "Consultando historial"

        lblMensajeVacio.text =
            "Obteniendo tus servicios realizados..."

        navigationItem.rightBarButtonItem?
            .isEnabled = false

        let identificador =
            Sesion.shared.identificador

        OrdenService.shared.obtenerHistorial {
            [weak self] resultado in

            guard let self,
                  identificador ==
                    Sesion.shared.identificador else {

                return
            }

            switch resultado {

            case .success(let ordenes):

                self.ordenes = ordenes

                if ordenes.isEmpty {

                    self.finalizarCarga()

                    self.mostrarHistorial()

                    return
                }

                self.cargarCalificaciones(
                    identificador: identificador
                )

            case .failure(let error):

                self.finalizarCarga()

                self.mostrarError(
                    error.localizedDescription
                )
            }
        }
    }

    private func cargarCalificaciones(
        identificador: UUID
    ) {

        CalificacionService.shared.obtenerCalificaciones {
            [weak self] resultado in

            guard let self,
                  identificador ==
                    Sesion.shared.identificador else {

                return
            }

            switch resultado {

            case .success(let calificaciones):

                self.calificaciones.removeAll()

                for calificacion in calificaciones {

                    self.calificaciones[
                        calificacion.ods_id
                    ] = calificacion
                }

                self.calificacionesDisponibles =
                    true

            case .failure:

                self.calificacionesDisponibles =
                    false
            }

            self.finalizarCarga()

            self.mostrarHistorial()
        }
    }

    private func finalizarCarga() {

        cargando = false

        navigationItem.rightBarButtonItem?
            .isEnabled = true

        tblHistorial.refreshControl?
            .endRefreshing()
    }

    private func mostrarHistorial() {

        let cantidad = ordenes.count

        vistaVacia.isHidden =
            !ordenes.isEmpty

        tblHistorial.isHidden =
            ordenes.isEmpty

        lblResumen.isHidden =
            ordenes.isEmpty

        if ordenes.isEmpty {

            lblTituloVacio.text =
                "Sin servicios realizados"

            lblMensajeVacio.text =
                "Los servicios entregados de tus vehículos aparecerán aquí."
        }

        let resumen = cantidad == 1
            ? "1 servicio realizado"
            : "\(cantidad) servicios realizados"

        if calificacionesDisponibles {

            let calificadas = ordenes.filter {

                calificaciones[$0.id] != nil

            }.count

            lblResumen.text =
                "\(resumen) · \(calificadas) con calificación"

        } else {

            lblResumen.text =
                "\(resumen)\nCalificaciones no disponibles"
        }

        tblHistorial.reloadData()
    }

    private func mostrarError(
        _ mensaje: String
    ) {

        vistaVacia.isHidden = false

        tblHistorial.isHidden = true

        lblResumen.isHidden = true

        lblTituloVacio.text =
            "Historial no disponible"

        lblMensajeVacio.text = mensaje
    }

    // MARK: - Tabla

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return ordenes.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "HistorialCell",
            for: indexPath
        )

        let orden = ordenes[indexPath.row]

        let fecha = orden.fecha_salida.map {

            FechaAPI.mostrar($0)

        } ?? "Fecha no disponible"

        var detalle =
            "\(orden.nombreVehiculo) · \(fecha)"

        if let calificacion =
            calificaciones[orden.id] {

            detalle +=
                "\n\(calificacion.estrellasTexto) · Calificado"

        } else if calificacionesDisponibles,
                  orden.estado_actual == .entregado {

            detalle +=
                "\nPendiente de calificación"
        }

        cell.textLabel?.text =
            orden.descripcion

        cell.textLabel?.numberOfLines = 0

        cell.detailTextLabel?.text =
            detalle

        cell.detailTextLabel?.numberOfLines = 0

        cell.imageView?.image = UIImage(
            systemName: "checkmark.seal.fill"
        )

        cell.imageView?.tintColor =
            orden.estado_actual.color

        cell.accessoryType =
            .disclosureIndicator

        cell.selectionStyle =
            .default

        return cell
    }

    // MARK: - Detalle

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(
            at: indexPath,
            animated: true
        )

        if cargando || consultandoDetalle {
            return
        }

        consultarDetalle(
            id: ordenes[indexPath.row].id
        )
    }

    private func consultarDetalle(
        id: String
    ) {

        consultandoDetalle = true

        navigationItem.rightBarButtonItem?
            .isEnabled = false

        let identificador =
            Sesion.shared.identificador

        OrdenService.shared.obtenerDetalle(
            id: id
        ) { [weak self] resultado in

            guard let self,
                  identificador ==
                    Sesion.shared.identificador else {

                return
            }

            switch resultado {

            case .success(let orden):

                self.consultarCalificacion(
                    orden: orden,
                    identificador: identificador
                )

            case .failure(let error):

                self.finalizarConsultaDetalle()

                if self.viewIfLoaded?.window != nil {

                    self.mostrarAlerta(
                        titulo: "No se pudo consultar",
                        mensaje: error.localizedDescription
                    )
                }
            }
        }
    }

    private func consultarCalificacion(
        orden: Orden,
        identificador: UUID
    ) {

        CalificacionService.shared.obtenerDetalle(
            id: orden.id
        ) { [weak self] resultado in

            guard let self,
                  identificador ==
                    Sesion.shared.identificador else {

                return
            }

            self.finalizarConsultaDetalle()

            guard self.viewIfLoaded?.window != nil else {

                return
            }

            switch resultado {

            case .success(let calificacion):

                self.calificaciones[orden.id] =
                    calificacion

                self.tblHistorial.reloadData()

                if self.calificacionesDisponibles {

                    self.mostrarHistorial()
                }

                self.mostrarDetalle(
                    orden,
                    calificacion: calificacion,
                    consultaDisponible: true
                )

            case .failure(let error):

                self.mostrarDetalle(
                    orden,
                    calificacion: nil,
                    consultaDisponible: false,
                    advertencia: error.localizedDescription
                )
            }
        }
    }

    private func finalizarConsultaDetalle() {

        consultandoDetalle = false

        navigationItem.rightBarButtonItem?
            .isEnabled = true
    }

    private func mostrarDetalle(
        _ orden: Orden,
        calificacion: Calificacion?,
        consultaDisponible: Bool,
        advertencia: String? = nil
    ) {

        var mensaje = orden.detalleTexto

        if let calificacion {

            mensaje +=
                "\n\nCalificación: \(calificacion.estrellasTexto)"

        } else if consultaDisponible,
                  orden.estado_actual == .entregado {

            mensaje +=
                "\n\nPendiente de calificación"

        } else if let advertencia {

            mensaje +=
                "\n\nCalificación no disponible.\n\(advertencia)"
        }

        let alerta = UIAlertController(
            title: "Detalle del servicio",
            message: mensaje,
            preferredStyle: .alert
        )

        if let calificacion {

            alerta.addAction(
                UIAlertAction(
                    title: "Ver mi calificación",
                    style: .default
                ) { [weak self] _ in

                    self?.abrirCalificacion(
                        orden: orden,
                        existente: calificacion
                    )
                }
            )

        } else if consultaDisponible,
                  orden.estado_actual == .entregado {

            alerta.addAction(
                UIAlertAction(
                    title: "Calificar atención",
                    style: .default
                ) { [weak self] _ in

                    self?.abrirCalificacion(
                        orden: orden,
                        existente: nil
                    )
                }
            )

        } else if !consultaDisponible {

            alerta.addAction(
                UIAlertAction(
                    title: "Volver a consultar",
                    style: .default
                ) { [weak self] _ in

                    self?.consultarDetalle(
                        id: orden.id
                    )
                }
            )
        }

        alerta.addAction(
            UIAlertAction(
                title: "Cerrar",
                style: .cancel
            )
        )

        present(alerta, animated: true)
    }

    private func abrirCalificacion(
        orden: Orden,
        existente: Calificacion?
    ) {

        guard orden.estado_actual == .entregado else {
            return
        }

        let controlador = storyboard?
            .instantiateViewController(
                withIdentifier: "CalificarViewController"
            ) as? CalificarViewController

        guard let controlador else {

            return
        }

        controlador.orden = orden

        controlador.calificacionExistente =
            existente

        navigationController?
            .pushViewController(
                controlador,
                animated: true
            )
    }
}
