import UIKit
import CoreData

class VehiculosViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, AgregarVehiculoDelegate {
    
    @IBOutlet weak var lblResumen: UILabel!
    @IBOutlet weak var tblVehiculos: UITableView!
    
    private var vehiculos: [VehiculoEntity] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()

        tblVehiculos.delegate = self
        tblVehiculos.dataSource = self

        configurarInterfaz()
        cargarVehiculos()
    }

    private func configurarInterfaz() {
        VeraMotorsTheme.styleScreen(view)
        VeraMotorsTheme.styleCaption(lblResumen)
        VeraMotorsTheme.styleTable(tblVehiculos)

        tblVehiculos.layer.cornerRadius = 14
        tblVehiculos.clipsToBounds = true
        tblVehiculos.estimatedRowHeight = 76
    }
    
    private func cargarVehiculos() {
        let request: NSFetchRequest<VehiculoEntity> = VehiculoEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "marca", ascending: true)]

        do {
            vehiculos = try contexto.fetch(request)
            lblResumen.text = "Vehículos registrados: \(vehiculos.count)"
            tblVehiculos.reloadData()
        } catch {
            print("Error al cargar vehículos: \(error.localizedDescription)")
        }
    }
    
    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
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

        VeraMotorsTheme.styleCell(cell)

        cell.textLabel?.text = vehiculo.nombreCompleto
        cell.detailTextLabel?.text = "Placa: \(vehiculo.placa)"
        cell.imageView?.image = UIImage(systemName: "car.fill")
        cell.imageView?.tintColor = VeraMotorsTheme.primary

        return cell
    }
    
    // MARK: - Deslizar: derecha a izquierda elimina, izquierda a derecha edita
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let eliminar = UIContextualAction(style: .destructive, title: "Eliminar") { [weak self] _, _, completionHandler in
            guard let self else {
                completionHandler(false)
                return
            }
            let vehiculo = self.vehiculos[indexPath.row]
            self.contexto.delete(vehiculo)
            self.vehiculos.remove(at: indexPath.row)
            self.guardarContexto()
            self.lblResumen.text = "Vehículos registrados: \(self.vehiculos.count)"
            tableView.deleteRows(at: [indexPath], with: .automatic)
            completionHandler(true)
        }
        return UISwipeActionsConfiguration(actions: [eliminar])
    }

    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let vehiculo = vehiculos[indexPath.row]
        let editar = UIContextualAction(style: .normal, title: "Editar") { [weak self] _, _, completionHandler in
            self?.performSegue(withIdentifier: "mostrarAgregarVehiculo", sender: vehiculo)
            completionHandler(true)
        }
        editar.backgroundColor = .systemBlue
        return UISwipeActionsConfiguration(actions: [editar])
    }
    
    // MARK: - Navegación (el botón "+ Agregar vehículo" manda el botón como sender, así que vehiculoAEditar queda nil)
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "mostrarAgregarVehiculo",
           let destino = segue.destination as? AgregarVehiculoViewController {
            destino.delegate = self
            destino.vehiculoAEditar = sender as? VehiculoEntity
        }
    }

    // MARK: - AgregarVehiculoDelegate
    func agregarVehiculo(marca: String, modelo: String, placa: String) {
        let vehiculo = VehiculoEntity(context: contexto)
        vehiculo.id = UUID()
        vehiculo.marca = marca
        vehiculo.modelo = modelo
        vehiculo.placa = placa

        guardarContexto()
        cargarVehiculos()
    }

    func actualizarVehiculo(_ vehiculo: VehiculoEntity, marca: String, modelo: String, placa: String) {
        vehiculo.marca = marca
        vehiculo.modelo = modelo
        vehiculo.placa = placa

        guardarContexto()
        cargarVehiculos()
    }
    
}
