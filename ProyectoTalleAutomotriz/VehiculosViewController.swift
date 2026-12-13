import UIKit
import CoreData

class VehiculosViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource,
    AgregarVehiculoDelegate {

    @IBOutlet weak var lblResumen: UILabel!
    @IBOutlet weak var tblVehiculos: UITableView!

    private var vehiculos: [VehiculoEntity] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        tblVehiculos.delegate = self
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

    // MARK: - Eliminar

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {

        let eliminar = UIContextualAction(
            style: .destructive,
            title: "Eliminar"
        ) { [weak self] _, _, completion in

            guard let self else {
                completion(false)
                return
            }

            let vehiculo = self.vehiculos[indexPath.row]

            self.contexto.delete(vehiculo)
            self.guardarContexto()

            self.vehiculos.remove(at: indexPath.row)
            self.actualizarResumen()

            tableView.deleteRows(
                at: [indexPath],
                with: .automatic
            )

            completion(true)
        }

        return UISwipeActionsConfiguration(
            actions: [eliminar]
        )
    }

    // MARK: - Editar

    func tableView(
        _ tableView: UITableView,
        leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {

        let vehiculo = vehiculos[indexPath.row]

        let editar = UIContextualAction(
            style: .normal,
            title: "Editar"
        ) { [weak self] _, _, completion in

            self?.performSegue(
                withIdentifier: "mostrarAgregarVehiculo",
                sender: vehiculo
            )

            completion(true)
        }

        editar.backgroundColor = .systemBlue

        return UISwipeActionsConfiguration(
            actions: [editar]
        )
    }

    // MARK: - Navegación

    override func prepare(
        for segue: UIStoryboardSegue,
        sender: Any?
    ) {
        if segue.identifier == "mostrarAgregarVehiculo",
           let destino = segue.destination
            as? AgregarVehiculoViewController {

            destino.delegate = self
            destino.vehiculoAEditar = sender as? VehiculoEntity
        }
    }

    // MARK: - Agregar vehículo

    func agregarVehiculo(
        marca: String,
        modelo: String,
        placa: String
    ) {
        let vehiculo = VehiculoEntity(context: contexto)

        vehiculo.id = UUID()
        vehiculo.marca = marca
        vehiculo.modelo = modelo
        vehiculo.placa = placa

        guardarContexto()
        cargarVehiculos()
    }

    // MARK: - Actualizar vehículo

    func actualizarVehiculo(
        _ vehiculo: VehiculoEntity,
        marca: String,
        modelo: String,
        placa: String
    ) {
        vehiculo.marca = marca
        vehiculo.modelo = modelo
        vehiculo.placa = placa

        guardarContexto()
        cargarVehiculos()
    }
}
