import UIKit
import CoreData

class HistorialViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource {

    @IBOutlet weak var tblHistorial: UITableView!
    @IBOutlet weak var lblResumen: UILabel!
    @IBOutlet weak var vistaVacia: UIView!

    private var ordenes: [OrdenServicioEntity] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        tblHistorial.delegate = self
        tblHistorial.dataSource = self
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        cargarHistorial()
    }

    private func cargarHistorial() {
        ordenes = OrdenServicioEntity.buscar(
            en: contexto,
            terminadas: true
        )

        vistaVacia.isHidden = !ordenes.isEmpty
        tblHistorial.isHidden = ordenes.isEmpty
        lblResumen.isHidden = ordenes.isEmpty

        if ordenes.count == 1 {
            lblResumen.text = "1 servicio realizado"
        } else {
            lblResumen.text = "\(ordenes.count) servicios realizados"
        }

        tblHistorial.reloadData()
    }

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

        cell.textLabel?.text = orden.descripcion

        cell.detailTextLabel?.text =
            "\(orden.nombreVehiculo) · \(orden.ultimaActualizacion.textoCorto)"

        cell.imageView?.image = UIImage(
            systemName: "checkmark.seal.fill"
        )

        cell.imageView?.tintColor = orden.colorEstado

        return cell
    }
}
