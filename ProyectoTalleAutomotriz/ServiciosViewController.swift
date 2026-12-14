import UIKit

class ServiciosViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource {

    @IBOutlet weak var lblVehiculo: UILabel!
    @IBOutlet weak var lblPlaca: UILabel!
    @IBOutlet weak var lblEstado: UILabel!
    @IBOutlet weak var prgProgreso: UIProgressView!
    @IBOutlet weak var lblProgreso: UILabel!
    @IBOutlet weak var lblEtapaActual: UILabel!

    @IBOutlet weak var tblEtapas: UITableView!

    @IBOutlet weak var vistaVacia: UIView!
    @IBOutlet weak var vistaServicio: UIView!

    @IBOutlet weak var lblTituloVacio: UILabel!
    @IBOutlet weak var lblMensajeVacio: UILabel!

    @IBOutlet weak var btnSeleccionarOrden: UIButton!
    @IBOutlet weak var btnCalificar: UIButton!
    @IBOutlet weak var lblActualizacionServicio: UILabel!

    private var ordenes: [Orden] = []

    private var ordenSeleccionada: Orden?

    private var estados: [HistorialEstado] = []

    private var historialDisponible = false

    private var cargando = false

    private var consultaDetalle = UUID()

    override func viewDidLoad() {

        super.viewDidLoad()

        tblEtapas.delegate = self
        tblEtapas.dataSource = self
        tblEtapas.allowsSelection = false

        lblProgreso.isHidden = true
        prgProgreso.isHidden = true

        btnCalificar.isHidden = true

        btnSeleccionarOrden.showsMenuAsPrimaryAction =
            true

        navigationItem.rightBarButtonItem =
            UIBarButtonItem(
                barButtonSystemItem: .refresh,
                target: self,
                action: #selector(actualizar)
            )

        cargarOrdenes()
    }

    @objc private func actualizar() {

        cargarOrdenes()
    }

    private func cargarOrdenes() {

        if cargando {
            return
        }

        cargando = true

        consultaDetalle = UUID()

        navigationItem.rightBarButtonItem?
            .isEnabled = false

        mostrarMensaje(
            titulo: "Consultando servicios",
            mensaje: "Obteniendo tus órdenes activas..."
        )

        OrdenService.shared.obtenerActivas {
            [weak self] resultado in

            guard let self else {
                return
            }

            self.cargando = false

            self.navigationItem.rightBarButtonItem?
                .isEnabled = true

            switch resultado {

            case .success(let ordenes):

                let idAnterior =
                    self.ordenSeleccionada?.id

                self.ordenes = ordenes

                guard let primera = ordenes.first else {

                    self.ordenSeleccionada = nil

                    self.mostrarMensaje(
                        titulo: "Sin servicios activos",
                        mensaje: "Cuando tu vehículo ingrese al taller, podrás consultar aquí su servicio."
                    )

                    return
                }

                let seleccionada = ordenes.first {
                    $0.id == idAnterior
                } ?? primera

                self.seleccionarOrden(seleccionada)

            case .failure(let error):

                self.mostrarMensaje(
                    titulo: "Consulta no disponible",
                    mensaje: error.localizedDescription
                )
            }
        }
    }

    private func configurarSelector() {

        btnSeleccionarOrden.isHidden =
            ordenes.count <= 1

        btnSeleccionarOrden.configuration?.title =
            "Cambiar servicio (\(ordenes.count))"

        let acciones = ordenes.map { orden in

            UIAction(
                title: "\(orden.nombreVehiculo) · \(orden.vehiculo.placa)",
                subtitle: orden.codigo_ods,
                image: UIImage(systemName: "car.fill"),
                state: orden.id == ordenSeleccionada?.id
                    ? .on : .off
            ) { [weak self] _ in

                self?.seleccionarOrden(orden)
            }
        }

        btnSeleccionarOrden.menu = UIMenu(
            title: "Seleccionar servicio",
            children: acciones
        )
    }

    private func seleccionarOrden(_ orden: Orden) {

        ordenSeleccionada = orden

        estados.removeAll()

        historialDisponible = false

        let consulta = UUID()

        consultaDetalle = consulta

        configurarSelector()

        mostrarOrden(orden)

        lblEtapaActual.text =
            "Consultando etapas..."

        tblEtapas.reloadData()

        OrdenService.shared.obtenerEstados(
            id: orden.id
        ) { [weak self] resultado in

            guard let self,
                  self.consultaDetalle == consulta else {

                return
            }

            switch resultado {

            case .success(let estados):

                self.estados = estados

                self.historialDisponible = true

                self.lblEtapaActual.text =
                    "Etapa actual: \(orden.estado_actual.nombre)"

            case .failure:

                self.historialDisponible = false

                self.lblEtapaActual.text =
                    "Historial de etapas no disponible"
            }

            self.tblEtapas.reloadData()
        }
    }

    private func mostrarOrden(_ orden: Orden) {

        vistaVacia.isHidden = true

        vistaServicio.isHidden = false

        lblVehiculo.text =
            orden.nombreVehiculo

        lblPlaca.text =
            "\(orden.vehiculo.placa) · \(orden.codigo_ods)"

        lblEstado.text =
            orden.estado_actual.nombre

        lblEstado.textColor =
            orden.estado_actual.color

        lblActualizacionServicio.text =
            "Actualizado: \(FechaAPI.mostrar(orden.updated_at))"
    }

    private func mostrarMensaje(
        titulo: String,
        mensaje: String
    ) {

        vistaServicio.isHidden = true

        vistaVacia.isHidden = false

        lblTituloVacio.text = titulo

        lblMensajeVacio.text = mensaje
    }

    // MARK: - Tabla

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        if ordenSeleccionada == nil {
            return 0
        }

        return EstadoOrden.allCases.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "EtapaCell",
            for: indexPath
        )

        let etapa =
            EstadoOrden.allCases[indexPath.row]

        cell.textLabel?.text = etapa.nombre

        cell.textLabel?.font =
            .systemFont(ofSize: 16)

        let esActual =
            etapa == ordenSeleccionada?.estado_actual

        let registro = estados.last {
            $0.estado_nuevo == etapa
        }

        if esActual {

            cell.textLabel?.font =
                .boldSystemFont(ofSize: 16)

            cell.detailTextLabel?.text =
                "Etapa actual"

            cell.detailTextLabel?.textColor =
                etapa.color

            cell.imageView?.image = UIImage(
                systemName: etapa.icono
            )

            cell.imageView?.tintColor =
                etapa.color

        } else if let registro {

            cell.detailTextLabel?.text =
                "Registrada: \(registro.fechaTexto)"

            cell.detailTextLabel?.textColor =
                .systemGreen

            cell.imageView?.image = UIImage(
                systemName: "checkmark.circle.fill"
            )

            cell.imageView?.tintColor =
                .systemGreen

        } else {

            cell.detailTextLabel?.text =
                historialDisponible
                    ? "Sin registro"
                    : "No disponible"

            cell.detailTextLabel?.textColor =
                .systemGray

            cell.imageView?.image = UIImage(
                systemName: "circle"
            )

            cell.imageView?.tintColor =
                .systemGray
        }

        return cell
    }

    override func shouldPerformSegue(
        withIdentifier identifier: String,
        sender: Any?
    ) -> Bool {

        if identifier == "mostrarCalificarAtencion" {

            return false
        }

        return super.shouldPerformSegue(
            withIdentifier: identifier,
            sender: sender
        )
    }
}
