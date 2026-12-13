import UIKit
import CoreData

class AvisosViewController: UIViewController,  UITableViewDelegate, UITableViewDataSource {
    @IBOutlet weak var tblAvisos: UITableView!
    
    private var avisos: [NotificacionEntity] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tblAvisos.delegate = self
        tblAvisos.dataSource = self
        tblAvisos.rowHeight = UITableView.automaticDimension
        cargarAvisos()
        
    }
    
    private func cargarAvisos() {
        let request: NSFetchRequest<NotificacionEntity> = NotificacionEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "fecha", ascending: false)]

        do {
            avisos = try contexto.fetch(request)
            tblAvisos.reloadData()
        } catch {
            print("Error al cargar avisos: \(error.localizedDescription)")
        }
    }

    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return avisos.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "AvisoCell", for: indexPath)
        let aviso = avisos[indexPath.row]

        cell.textLabel?.text = aviso.titulo
        cell.textLabel?.font = aviso.leida ? .systemFont(ofSize: 17) : .boldSystemFont(ofSize: 17)
        cell.detailTextLabel?.text = "\(aviso.mensaje)\n\(aviso.fecha.textoCorto)"
        cell.detailTextLabel?.numberOfLines = 0
        cell.imageView?.image = UIImage(systemName: aviso.icono)
        cell.imageView?.tintColor = aviso.colorIcono
        return cell
    }

    // MARK: - UITableViewDelegate
    // Tocar un aviso lo marca como leído
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let aviso = avisos[indexPath.row]
        if !aviso.leida {
            aviso.leida = true
            guardarContexto()
            tableView.reloadRows(at: [indexPath], with: .automatic)
        }
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let eliminar = UIContextualAction(style: .destructive, title: "Eliminar") { [weak self] _, _, completionHandler in
            guard let self else {
                completionHandler(false)
                return
            }
            let aviso = self.avisos[indexPath.row]
            self.contexto.delete(aviso)
            self.avisos.remove(at: indexPath.row)
            self.guardarContexto()
            tableView.deleteRows(at: [indexPath], with: .automatic)
            completionHandler(true)
        }
        return UISwipeActionsConfiguration(actions: [eliminar])
    }
    
}
