import UIKit

class VehiculosViewController: UIViewController, UITableViewDataSource {

    @IBOutlet weak var lblResumen: UILabel!
    @IBOutlet weak var vistaVacia: UIView!
    @IBOutlet weak var tblVehiculos: UITableView!

    private var vehiculos: [Vehiculo] = []
    private var cargando = false

    override func viewDidLoad() {
        super.viewDidLoad()

        tblVehiculos.dataSource = self

        let refresh = UIRefreshControl()
        refresh.addTarget(
            self,
            action: #selector(cargarVehiculos),
            for: .valueChanged
        )
        tblVehiculos.refreshControl = refresh

        cargarVehiculos()
    }

    @objc private func cargarVehiculos() {
        guard !cargando else { return }

        cargando = true
        vehiculos.removeAll()

        tblVehiculos.reloadData()
        lblResumen.text = "Cargando vehículos..."
        vistaVacia.isHidden = true
        tblVehiculos.isHidden = false

        let identificador = Sesion.shared.identificador

        VehiculoService.shared.obtenerTodos { [weak self] resultado in
            guard let self else { return }

            self.cargando = false
            self.tblVehiculos.refreshControl?.endRefreshing()

            guard identificador == Sesion.shared.identificador else {
                return
            }

            switch resultado {
            case .success(let vehiculos):
                self.vehiculos = vehiculos
                self.actualizarResumen()
                self.tblVehiculos.reloadData()

            case .failure(let error):
                self.mostrarError(mensaje: error.localizedDescription)
            }
        }
    }

    private func actualizarResumen() {
        let cantidad = vehiculos.count

        vistaVacia.isHidden = !vehiculos.isEmpty
        tblVehiculos.isHidden = vehiculos.isEmpty

        lblResumen.text = cantidad == 1
            ? "1 vehículo"
            : "\(cantidad) vehículos"
    }

    private func mostrarError(mensaje: String) {
        vehiculos.removeAll()
        tblVehiculos.reloadData()

        lblResumen.text = "No se pudieron cargar los vehículos"
        vistaVacia.isHidden = true
        tblVehiculos.isHidden = false

        let alerta = UIAlertController(
            title: "Error",
            message: mensaje,
            preferredStyle: .alert
        )

        alerta.addAction(UIAlertAction(
            title: "Cancelar",
            style: .cancel
        ))

        alerta.addAction(UIAlertAction(
            title: "Reintentar",
            style: .default
        ) { [weak self] _ in
            self?.cargarVehiculos()
        })

        present(alerta, animated: true)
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

        if let anio = vehiculo.anio {
            cell.detailTextLabel?.text = "\(vehiculo.placa) · \(anio)"
        } else {
            cell.detailTextLabel?.text = vehiculo.placa
        }

        cell.imageView?.image = UIImage(systemName: "car.fill")

        return cell
    }
}
