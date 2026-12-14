import UIKit

class ReclamosViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource {

    @IBOutlet weak var tblReclamos: UITableView!
    @IBOutlet weak var lblResumen: UILabel!
    @IBOutlet weak var vistaVacia: UIView!

    @IBOutlet weak var lblTituloVacio: UILabel!
    @IBOutlet weak var lblMensajeVacio: UILabel!

    private var reclamos: [Reclamo] = []

    private var cargando = false

    override func viewDidLoad() {

        super.viewDidLoad()

        tblReclamos.delegate = self
        tblReclamos.dataSource = self

        let refresh = UIRefreshControl()

        refresh.addTarget(
            self,
            action: #selector(cargarReclamos),
            for: .valueChanged
        )

        tblReclamos.refreshControl = refresh

        navigationItem.rightBarButtonItem =
            UIBarButtonItem(
                barButtonSystemItem: .refresh,
                target: self,
                action: #selector(cargarReclamos)
            )
    }

    override func viewWillAppear(_ animated: Bool) {

        super.viewWillAppear(animated)

        cargarReclamos()
    }

    @objc private func cargarReclamos() {

        if cargando {
            return
        }

        cargando = true

        navigationItem.rightBarButtonItem?
            .isEnabled = false

        reclamos.removeAll()

        tblReclamos.reloadData()

        mostrarMensaje(
            titulo: "Consultando reclamos",
            mensaje: "Obteniendo tus solicitudes..."
        )

        let identificador =
            Sesion.shared.identificador

        ReclamoService.shared.obtenerReclamos {
            [weak self] resultado in

            guard let self else {
                return
            }

            self.cargando = false

            self.navigationItem.rightBarButtonItem?
                .isEnabled = true

            self.tblReclamos.refreshControl?
                .endRefreshing()

            guard identificador ==
                Sesion.shared.identificador else {

                return
            }

            switch resultado {

            case .success(let reclamos):

                self.reclamos = reclamos

                self.actualizarResumen()

                self.tblReclamos.reloadData()

            case .failure(let error):

                self.mostrarMensaje(
                    titulo: "Consulta no disponible",
                    mensaje: error.localizedDescription
                )
            }
        }
    }

    private func actualizarResumen() {

        let cantidad = reclamos.count

        if cantidad == 0 {

            mostrarMensaje(
                titulo: "Sin reclamos registrados",
                mensaje: "Aquí podrás consultar y dar seguimiento a tus reclamos."
            )

            return
        }

        vistaVacia.isHidden = true

        tblReclamos.isHidden = false

        lblResumen.isHidden = false

        lblResumen.text = cantidad == 1
            ? "1 reclamo registrado"
            : "\(cantidad) reclamos registrados"
    }

    private func mostrarMensaje(
        titulo: String,
        mensaje: String
    ) {

        vistaVacia.isHidden = false

        tblReclamos.isHidden = true

        lblResumen.isHidden = true

        lblTituloVacio.text = titulo

        lblMensajeVacio.text = mensaje
    }

    // MARK: - Tabla

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return reclamos.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "ReclamoCell",
            for: indexPath
        )

        let reclamo = reclamos[indexPath.row]

        cell.textLabel?.text = reclamo.titulo

        cell.detailTextLabel?.text =
            "\(reclamo.estadoTexto) · \(reclamo.fechaTexto)"

        cell.detailTextLabel?.textColor =
            reclamo.colorEstado

        cell.imageView?.image = UIImage(
            systemName: reclamo.iconoEstado
        )

        cell.imageView?.tintColor =
            reclamo.colorEstado

        cell.accessoryType = .disclosureIndicator

        return cell
    }

    // MARK: - Navegación

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(
            at: indexPath,
            animated: true
        )

        performSegue(
            withIdentifier: "mostrarDetalleReclamo",
            sender: reclamos[indexPath.row]
        )
    }

    override func prepare(
        for segue: UIStoryboardSegue,
        sender: Any?
    ) {

        if segue.identifier == "mostrarDetalleReclamo",
           let destino = segue.destination
                as? DetalleReclamoViewController {

            destino.reclamo = sender as? Reclamo
        }
    }
}
