import UIKit
import CoreData

class ServiciosViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource,
    CalificarDelegate {

    @IBOutlet weak var lblVehiculo: UILabel!
    @IBOutlet weak var lblPlaca: UILabel!
    @IBOutlet weak var lblEstado: UILabel!
    @IBOutlet weak var prgProgreso: UIProgressView!
    @IBOutlet weak var lblProgreso: UILabel!
    @IBOutlet weak var lblEtapaActual: UILabel!
    @IBOutlet weak var tblEtapas: UITableView!

    private var orden: OrdenServicioEntity?

    private let azul = UIColor(
        red: 49.0 / 255,
        green: 93.0 / 255,
        blue: 136.0 / 255,
        alpha: 1
    )

    override func viewDidLoad() {
        super.viewDidLoad()

        tblEtapas.delegate = self
        tblEtapas.dataSource = self
        tblEtapas.allowsSelection = false

        configurarInterfaz()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        orden = OrdenServicioEntity.actual(en: contexto)

        mostrarOrden()
        tblEtapas.reloadData()
    }

    private func configurarInterfaz() {
        view.backgroundColor = UIColor(
            red: 245.0 / 255,
            green: 247.0 / 255,
            blue: 250.0 / 255,
            alpha: 1
        )

        view.tintColor = azul

        VeraMotorsTheme.styleBody(lblVehiculo)
        VeraMotorsTheme.styleCaption(lblPlaca)
        VeraMotorsTheme.styleBody(lblEstado)
        VeraMotorsTheme.styleCaption(lblEtapaActual)
        VeraMotorsTheme.styleBody(lblProgreso)

        lblVehiculo.font = .systemFont(
            ofSize: 18,
            weight: .semibold
        )

        lblPlaca.font = .systemFont(ofSize: 13)

        lblEstado.font = .systemFont(
            ofSize: 14,
            weight: .medium
        )

        lblEtapaActual.font = .systemFont(ofSize: 13)

        lblProgreso.font = .systemFont(
            ofSize: 18,
            weight: .semibold
        )

        lblProgreso.textColor = azul
        lblProgreso.textAlignment = .right

        prgProgreso.progressTintColor = azul

        prgProgreso.trackTintColor = UIColor(
            red: 203.0 / 255,
            green: 217.0 / 255,
            blue: 233.0 / 255,
            alpha: 1
        )

        prgProgreso.layer.cornerRadius = 3
        prgProgreso.clipsToBounds = true

        VeraMotorsTheme.styleTable(tblEtapas)

        tblEtapas.backgroundColor = .clear
        tblEtapas.separatorStyle = .none
        tblEtapas.rowHeight = UITableView.automaticDimension
        tblEtapas.estimatedRowHeight = 64
        tblEtapas.layer.cornerRadius = 0
    }

    private func mostrarOrden() {
        guard let orden else {
            lblVehiculo.text = "Sin servicio activo"
            lblPlaca.text = nil
            lblEstado.text = "Sin órdenes"
            lblEstado.textColor = .systemGray
            lblProgreso.text = "0%"
            lblEtapaActual.text = nil

            lblPlaca.isHidden = true
            lblEtapaActual.isHidden = true

            prgProgreso.progress = 0

            return
        }

        lblPlaca.isHidden = false
        lblEtapaActual.isHidden = false

        lblVehiculo.text = orden.nombreVehiculo
        lblPlaca.text = orden.placaVehiculo
        lblEstado.text = orden.estadoTexto
        lblEstado.textColor = orden.colorEstado
        lblProgreso.text = "\(orden.progreso)%"
        lblEtapaActual.text = "Etapa actual: \(orden.etapa)"

        prgProgreso.progress = Float(orden.progreso) / 100
    }

    // MARK: - Etapas del servicio

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return OrdenServicioEntity.etapas.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "EtapaCell",
            for: indexPath
        )

        VeraMotorsTheme.styleCell(cell)

        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        cell.accessoryType = .none

        cell.textLabel?.text =
            OrdenServicioEntity.etapas[indexPath.row]

        cell.textLabel?.font = .systemFont(
            ofSize: 15,
            weight: .medium
        )

        cell.detailTextLabel?.font = .systemFont(ofSize: 13)

        if let orden {
            let icono = orden.iconoEtapa(indexPath.row)
            let esActual = indexPath.row == orden.indiceEtapa

            cell.detailTextLabel?.text =
                orden.textoEtapa(indexPath.row)

            cell.imageView?.image = UIImage(
                systemName: icono.nombre
            )

            cell.imageView?.tintColor = icono.color
            cell.detailTextLabel?.textColor = icono.color

            if esActual {
                cell.textLabel?.font = .systemFont(
                    ofSize: 16,
                    weight: .semibold
                )

                cell.textLabel?.textColor = azul
            }

        } else {
            cell.detailTextLabel?.text = "Pendiente"
            cell.detailTextLabel?.textColor = .systemGray

            cell.imageView?.image = UIImage(
                systemName: "circle"
            )

            cell.imageView?.tintColor = .systemGray3
        }

        return cell
    }

    // MARK: - Navegación

    override func prepare(
        for segue: UIStoryboardSegue,
        sender: Any?
    ) {
        if segue.identifier == "mostrarCalificarAtencion",
           let destino = segue.destination
            as? CalificarViewController {

            destino.delegate = self
        }
    }

    // MARK: - CalificarDelegate

    func guardarCalificacion(
        estrellas: Int,
        comentario: String
    ) {
        let calificacion = CalificacionEntity(
            context: contexto
        )

        calificacion.id = UUID()
        calificacion.estrellas = Int16(estrellas)
        calificacion.comentario = comentario
        calificacion.fecha = Date()

        guardarContexto()
    }
}
