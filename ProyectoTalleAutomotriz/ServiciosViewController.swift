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
    @IBOutlet weak var vistaVacia: UIView!
    @IBOutlet weak var vistaServicio: UIView!

    private var orden: OrdenServicioEntity?

    override func viewDidLoad() {
        super.viewDidLoad()

        tblEtapas.delegate = self
        tblEtapas.dataSource = self
        tblEtapas.allowsSelection = false
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        orden = OrdenServicioEntity.actual(en: contexto)

        mostrarOrden()
        tblEtapas.reloadData()
    }

    private func mostrarOrden() {
        vistaVacia.isHidden = orden != nil
        vistaServicio.isHidden = orden == nil

        guard let orden else {
            return
        }

        lblVehiculo.text = orden.nombreVehiculo
        lblPlaca.text = orden.placaVehiculo
        lblEstado.text = orden.estadoTexto
        lblEstado.textColor = orden.colorEstado

        lblProgreso.text = "\(orden.progreso)%"
        lblEtapaActual.text = "Etapa actual: \(orden.etapa)"

        prgProgreso.progress = Float(orden.progreso) / 100
    }

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        if orden == nil {
            return 0
        }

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

        cell.textLabel?.text =
            OrdenServicioEntity.etapas[indexPath.row]

        if let orden {
            let icono = orden.iconoEtapa(indexPath.row)

            cell.detailTextLabel?.text =
                orden.textoEtapa(indexPath.row)

            cell.imageView?.image = UIImage(
                systemName: icono.nombre
            )

            cell.imageView?.tintColor = icono.color
            cell.detailTextLabel?.textColor = icono.color

            if indexPath.row == orden.indiceEtapa {
                cell.textLabel?.font = .boldSystemFont(ofSize: 16)
            } else {
                cell.textLabel?.font = .systemFont(ofSize: 16)
            }
        }

        return cell
    }

    override func prepare(
        for segue: UIStoryboardSegue,
        sender: Any?
    ) {
        if segue.identifier == "mostrarCalificarAtencion",
           let destino = segue.destination as? CalificarViewController {

            destino.delegate = self
        }
    }

    func guardarCalificacion(
        estrellas: Int,
        comentario: String
    ) {
        let calificacion = CalificacionEntity(context: contexto)

        calificacion.id = UUID()
        calificacion.estrellas = Int16(estrellas)
        calificacion.comentario = comentario
        calificacion.fecha = Date()

        guardarContexto()
    }
}
