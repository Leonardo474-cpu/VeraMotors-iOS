import UIKit
import CoreData

class VehiculosViewController: UIViewController, UITableViewDataSource {

    @IBOutlet weak var lblResumen: UILabel!
    @IBOutlet weak var vistaVacia: UIView!
    @IBOutlet weak var tblVehiculos: UITableView!

    private var vehiculos: [VehiculoEntity] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        tblVehiculos.dataSource = self

        cargarVehiculos()
    }

    private func cargarVehiculos() {
        let request: NSFetchRequest<VehiculoEntity> =
            VehiculoEntity.fetchRequest()

        request.sortDescriptors = [
            NSSortDescriptor(key: "marca", ascending: true)
        ]

        do {
            vehiculos = try contexto.fetch(request)

            actualizarResumen()
            tblVehiculos.reloadData()
        } catch {
            print("Error al cargar vehículos: \(error.localizedDescription)")
        }
    }

    private func actualizarResumen() {
        let cantidad = vehiculos.count
        vistaVacia.isHidden = !vehiculos.isEmpty
        tblVehiculos.isHidden = vehiculos.isEmpty

        if cantidad == 1 {
            lblResumen.text = "1 vehículo"
        } else {
            lblResumen.text = "\(cantidad) vehículos"
        }
    }

    // MARK: - Tabla

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return vehiculos.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "VehiculoCell",
            for: indexPath
        )

        let vehiculo = vehiculos[indexPath.row]

        cell.textLabel?.text = vehiculo.nombreCompleto
        cell.detailTextLabel?.text = vehiculo.placa
        cell.imageView?.image = UIImage(systemName: "car.fill")

        return cell
    }
}
