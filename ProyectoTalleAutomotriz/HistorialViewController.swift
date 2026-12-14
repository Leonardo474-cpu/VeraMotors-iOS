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

    private var cargando = false

    private var consultandoDetalle = false

    override func viewDidLoad() {

        super.viewDidLoad()

        tblHistorial.delegate = self
        tblHistorial.dataSource = self
        tblHistorial.allowsSelection = true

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

    @objc private func cargarHistorial() {

        if cargando || consultandoDetalle {
            return
        }

        cargando = true

        ordenes.removeAll()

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

        OrdenService.shared.obtenerHistorial {
            [weak self] resultado in

            guard let self else {
                return
            }

            self.cargando = false

            self.navigationItem.rightBarButtonItem?
                .isEnabled = true

            self.tblHistorial.refreshControl?
                .endRefreshing()

            switch resultado {

            case .success(let ordenes):

                self.ordenes = ordenes

                self.mostrarHistorial()

            case .failure(let error):

                self.mostrarError(
                    error.localizedDescription
                )
            }
        }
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

        lblResumen.text =
            cantidad == 1
                ? "1 servicio realizado"
                : "\(cantidad) servicios realizados"

        tblHistorial.reloadData()
    }

    private func mostrarError(_ mensaje: String) {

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

        cell.textLabel?.text =
            orden.descripcion

        cell.detailTextLabel?.text =
            "\(orden.nombreVehiculo) · \(fecha)"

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

        let orden = ordenes[indexPath.row]

        consultarDetalle(id: orden.id)
    }

    private func consultarDetalle(id: String) {

        consultandoDetalle = true

        navigationItem.rightBarButtonItem?
            .isEnabled = false

        OrdenService.shared.obtenerDetalle(
            id: id
        ) { [weak self] resultado in

            guard let self else {
                return
            }

            self.consultandoDetalle = false

            self.navigationItem.rightBarButtonItem?
                .isEnabled = true

            guard self.viewIfLoaded?.window != nil else {
                return
            }

            switch resultado {

            case .success(let orden):

                self.mostrarDetalle(orden)

            case .failure(let error):

                if let errorAPI = error as? APIError,
                   case .sesionInvalida = errorAPI {

                    return
                }

                self.mostrarAlerta(
                    titulo: "No se pudo consultar",
                    mensaje: error.localizedDescription
                )
            }
        }
    }

    private func mostrarDetalle(_ orden: Orden) {

        let alerta = UIAlertController(
            title: "Detalle del servicio",
            message: orden.detalleTexto,
            preferredStyle: .alert
        )

        alerta.addAction(
            UIAlertAction(
                title: "Cerrar",
                style: .default
            )
        )

        present(alerta, animated: true)
    }
}
