import UIKit
import CoreData

class HistorialViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    @IBOutlet weak var tblHistorial: UITableView!
    
    private var ordenes: [OrdenServicioEntity] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        super.viewDidLoad()
        tblHistorial.delegate = self
        tblHistorial.dataSource = self
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Solo lectura: el historial son las órdenes ya entregadas
        ordenes = OrdenServicioEntity.buscar(en: contexto, terminadas: true)
        tblHistorial.reloadData()
    }

    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return ordenes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "HistorialCell", for: indexPath)
        let orden = ordenes[indexPath.row]

        cell.textLabel?.text = orden.descripcion
        cell.detailTextLabel?.text = "\(orden.nombreVehiculo) · \(orden.ultimaActualizacion.textoCorto)"
        cell.imageView?.image = UIImage(systemName: "checkmark.seal.fill")
        cell.imageView?.tintColor = orden.colorEstado
        return cell
    }
    

}
