import UIKit
import CoreData

class CitasViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource,
    AgregarCitaDelegate {

    @IBOutlet weak var tblCitas: UITableView!

    private var proxima: CitaEntity?
    private var otras: [CitaEntity] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        tblCitas.delegate = self
        tblCitas.dataSource = self

        cargarCitas()
    }

    private func cargarCitas() {
        let request: NSFetchRequest<CitaEntity> =
            CitaEntity.fetchRequest()

        request.sortDescriptors = [
            NSSortDescriptor(key: "fecha", ascending: true)
        ]

        do {
            let todas = try contexto.fetch(request)
            let ahora = Date()

            proxima = todas.first {
                $0.fecha >= ahora && $0.estado != "Cancelada"
            }

            otras = todas.filter { $0 !== proxima }

            tblCitas.reloadData()
        } catch {
            print("Error al cargar citas: \(error.localizedDescription)")
        }
    }

    private func cita(en indexPath: IndexPath) -> CitaEntity? {
        if indexPath.section == 0 {
            return proxima
        }

        return otras[indexPath.row]
    }

    // MARK: - Tabla

    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        if section == 0 {
            return proxima == nil ? 0 : 1
        }

        return otras.count
    }

    func tableView(
        _ tableView: UITableView,
        titleForHeaderInSection section: Int
    ) -> String? {

        if section == 0 {
            return proxima == nil ? nil : "Próxima cita"
        }

        return otras.isEmpty ? nil : "Otras citas"
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "CitaCell",
            for: indexPath
        )

        if let cita = cita(en: indexPath) {
            cell.textLabel?.text = cita.motivo

            cell.detailTextLabel?.text =
                "\(cita.fecha.textoCorto) · \(cita.estado)"

            cell.imageView?.image = UIImage(
                systemName: cita.iconoEstado
            )

            cell.imageView?.tintColor = cita.colorEstado
        }

        if indexPath.section == 0 {
            cell.backgroundColor = UIColor(
                red: 228.0 / 255,
                green: 237.0 / 255,
                blue: 247.0 / 255,
                alpha: 1
            )
        } else {
            cell.backgroundColor = .white
        }

        return cell
    }

    // MARK: - Eliminar cita

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {

        let eliminar = UIContextualAction(
            style: .destructive,
            title: "Eliminar"
        ) { [weak self] _, _, completion in

            guard let self,
                  let cita = self.cita(en: indexPath) else {
                completion(false)
                return
            }

            self.contexto.delete(cita)
            self.guardarContexto()
            self.cargarCitas()

            completion(true)
        }

        return UISwipeActionsConfiguration(
            actions: [eliminar]
        )
    }

    // MARK: - Navegación

    override func prepare(
        for segue: UIStoryboardSegue,
        sender: Any?
    ) {
        if segue.identifier == "mostrarAgregarCita",
           let destino = segue.destination
            as? AgregarCitaViewController {

            destino.delegate = self
        }
    }

    // MARK: - Agregar cita

    func agregarCita(fecha: Date, motivo: String) {
        let cita = CitaEntity(context: contexto)

        cita.id = UUID()
        cita.fecha = fecha
        cita.motivo = motivo
        cita.estado = "Pendiente"

        guardarContexto()
        cargarCitas()
    }
}
