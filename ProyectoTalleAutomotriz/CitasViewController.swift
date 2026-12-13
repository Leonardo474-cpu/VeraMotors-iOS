import UIKit
import CoreData

class CitasViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, AgregarCitaDelegate {
    @IBOutlet weak var tblCitas: UITableView!
    
    private var proxima: CitaEntity?
    private var otras: [CitaEntity] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()

        tblCitas.delegate = self
        tblCitas.dataSource = self

        configurarInterfaz()
        cargarCitas()
    }

    private func configurarInterfaz() {
        VeraMotorsTheme.styleScreen(view)
        VeraMotorsTheme.styleTable(tblCitas)

        tblCitas.layer.cornerRadius = 14
        tblCitas.clipsToBounds = true
        tblCitas.estimatedRowHeight = 80
    }
    
    private func cargarCitas() {
        let request: NSFetchRequest<CitaEntity> = CitaEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "fecha", ascending: true)]

        do {
            let todas = try contexto.fetch(request)
            let ahora = Date()
            // Próxima = la primera cita futura que no esté cancelada
            proxima = todas.first { $0.fecha >= ahora && $0.estado != "Cancelada" }
            otras = todas.filter { $0 !== proxima }
            tblCitas.reloadData()
        } catch {
            print("Error al cargar citas: \(error.localizedDescription)")
        }
    }

    private func cita(en indexPath: IndexPath) -> CitaEntity? {
        return indexPath.section == 0 ? proxima : otras[indexPath.row]
    }
    
    // MARK: - UITableViewDataSource
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return proxima == nil ? 0 : 1
        }
        return otras.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section == 0 {
            return proxima == nil ? nil : "Próxima cita"
        }
        return otras.isEmpty ? nil : "Otras citas"
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CitaCell", for: indexPath)
        VeraMotorsTheme.styleCell(cell)

        if let cita = cita(en: indexPath) {
            cell.textLabel?.text = cita.motivo
            cell.detailTextLabel?.text = "\(cita.fecha.textoCorto) · \(cita.estado)"
            cell.imageView?.image = UIImage(systemName: cita.iconoEstado)
            cell.imageView?.tintColor = cita.colorEstado
        }
        return cell
    }
    
    // MARK: - Deslizar (con secciones es más simple recargar todo)
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let eliminar = UIContextualAction(style: .destructive, title: "Eliminar") { [weak self] _, _, completionHandler in
            guard let self, let cita = self.cita(en: indexPath) else {
                completionHandler(false)
                return
            }
            self.contexto.delete(cita)
            self.guardarContexto()
            self.cargarCitas()
            completionHandler(true)
        }
        return UISwipeActionsConfiguration(actions: [eliminar])
    }

    // MARK: - Navegación
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "mostrarAgregarCita",
           let destino = segue.destination as? AgregarCitaViewController {
            destino.delegate = self
        }
    }

    // MARK: - AgregarCitaDelegate
    func agregarCita(fecha: Date, motivo: String) {
        let cita = CitaEntity(context: contexto)
        cita.id = UUID()
        cita.fecha = fecha
        cita.motivo = motivo
        cita.estado = "Pendiente"

        guardarContexto()
        cargarCitas()
    }
    
    
    // MARK: - Navigation @

}
