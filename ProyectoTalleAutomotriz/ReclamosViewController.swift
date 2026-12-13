import UIKit
import CoreData

//, UITableViewDelegate, UITableViewDataSource, AgregarReclamoDelegate
class ReclamosViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, AgregarReclamoDelegate {
    @IBOutlet weak var tblReclamos: UITableView!
    @IBOutlet weak var lblResumen: UILabel!
    
    private var reclamos: [ReclamoEntity] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tblReclamos.delegate = self
        tblReclamos.dataSource = self
        cargarReclamos()
    }
    
    private func cargarReclamos() {
        let request: NSFetchRequest<ReclamoEntity> = ReclamoEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "fecha", ascending: false)]

        do {
            reclamos = try contexto.fetch(request)
            lblResumen.text = "Total de reclamos y solicitudes: \(reclamos.count)"
            tblReclamos.reloadData()
        } catch {
            print("Error al cargar reclamos: \(error.localizedDescription)")
        }
    }
    
    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return reclamos.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ReclamoCell", for: indexPath)
        let reclamo = reclamos[indexPath.row]

        cell.textLabel?.text = reclamo.titulo
        cell.detailTextLabel?.text = "\(reclamo.estado) · \(reclamo.fecha.textoCorto)"
        cell.imageView?.image = UIImage(systemName: reclamo.iconoEstado)
        cell.imageView?.tintColor = reclamo.colorEstado
        return cell
    }

    // MARK: - UITableViewDelegate
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        performSegue(withIdentifier: "mostrarDetalleReclamo", sender: reclamos[indexPath.row])
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let eliminar = UIContextualAction(style: .destructive, title: "Eliminar") { [weak self] _, _, completionHandler in
            guard let self else {
                completionHandler(false)
                return
            }
            let reclamo = self.reclamos[indexPath.row]
            self.contexto.delete(reclamo)
            self.reclamos.remove(at: indexPath.row)
            self.guardarContexto()
            self.lblResumen.text = "Total de reclamos y solicitudes: \(self.reclamos.count)"
            tableView.deleteRows(at: [indexPath], with: .automatic)
            completionHandler(true)
        }
        return UISwipeActionsConfiguration(actions: [eliminar])
    }

    // MARK: - Navegación
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "mostrarAgregarReclamo",
           let destino = segue.destination as? AgregarReclamoViewController {
            destino.delegate = self
        }
        if segue.identifier == "mostrarDetalleReclamo",
           let destino = segue.destination as? DetalleReclamoViewController {
            destino.reclamo = sender as? ReclamoEntity
        }
    }
    
    // MARK: - AgregarReclamoDelegate
    func agregarReclamo(titulo: String, descripcion: String) {
        let reclamo = ReclamoEntity(context: contexto)
        reclamo.id = UUID()
        reclamo.titulo = titulo
        reclamo.descripcion = descripcion
        reclamo.estado = "Pendiente"
        reclamo.fecha = Date()

        guardarContexto()
        cargarReclamos()
    }
    
    // MARK: - Navigation {} @
}


