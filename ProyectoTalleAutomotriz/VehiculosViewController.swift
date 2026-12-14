import UIKit

class VehiculosViewController: UIViewController,
                               UITableViewDataSource {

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

        if cargando {
            return
        }

        cargando = true

        vehiculos.removeAll()
        tblVehiculos.reloadData()

        lblResumen.text = "Cargando vehículos..."

        vistaVacia.isHidden = true
        tblVehiculos.isHidden = false

        cargarPagina()
    }

    private func cargarPagina(cursor: String? = nil) {

        VehiculoService.shared.obtenerVehiculos(
            cursor: cursor
        ) { [weak self] resultado in

            DispatchQueue.main.async {

                guard let self else { return }

                switch resultado {

                case .success(let pagina):

                    self.vehiculos.append(
                        contentsOf: pagina.items
                    )

                    if let siguiente = pagina.next_cursor {

                        if siguiente == cursor {
                            self.mostrarError(
                                mensaje: "No se pudo completar la consulta."
                            )
                            return
                        }

                        self.cargarPagina(cursor: siguiente)

                    } else {

                        self.vehiculos.sort {
                            $0.nombreCompleto.localizedCaseInsensitiveCompare(
                                $1.nombreCompleto
                            ) == .orderedAscending
                        }

                        self.finalizarCarga()
                    }

                case .failure(let error):

                    self.mostrarError(
                        mensaje: error.localizedDescription
                    )
                }
            }
        }
    }

    private func finalizarCarga() {

        cargando = false

        tblVehiculos.refreshControl?.endRefreshing()
        tblVehiculos.reloadData()

        actualizarResumen()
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

    private func mostrarError(mensaje: String) {

        cargando = false

        vehiculos.removeAll()

        tblVehiculos.refreshControl?.endRefreshing()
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

            cell.detailTextLabel?.text =
                "\(vehiculo.placa) · \(anio)"

        } else {

            cell.detailTextLabel?.text = vehiculo.placa
        }

        cell.imageView?.image = UIImage(
            systemName: "car.fill"
        )

        return cell
    }
}
