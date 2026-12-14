import UIKit
import CoreData

class AvisosViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource {

    @IBOutlet weak var tblAvisos: UITableView!
    @IBOutlet weak var lblResumen: UILabel!
    @IBOutlet weak var vistaVacia: UIView!

    private var avisos: [NotificacionEntity] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        tblAvisos.delegate = self
        tblAvisos.dataSource = self
        tblAvisos.rowHeight = UITableView.automaticDimension
        tblAvisos.estimatedRowHeight = 90
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        cargarAvisos()
    }

    private func cargarAvisos() {
        let request: NSFetchRequest<NotificacionEntity> =
            NotificacionEntity.fetchRequest()

        request.sortDescriptors = [
            NSSortDescriptor(key: "fecha", ascending: false)
        ]

        do {
            avisos = try contexto.fetch(request)
            actualizarResumen()
            tblAvisos.reloadData()
        } catch {
            mostrarAlerta(
                titulo: "Error",
                mensaje: "No se pudieron cargar las notificaciones."
            )
        }
    }

    private func actualizarResumen() {
        let pendientes = avisos.filter { !$0.leida }.count

        vistaVacia.isHidden = !avisos.isEmpty
        tblAvisos.isHidden = avisos.isEmpty
        lblResumen.isHidden = avisos.isEmpty

        if pendientes == 0 {
            lblResumen.text = "Estás al día"
        } else if pendientes == 1 {
            lblResumen.text = "1 notificación sin leer"
        } else {
            lblResumen.text = "\(pendientes) notificaciones sin leer"
        }
    }

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return avisos.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "AvisoCell",
            for: indexPath
        )

        let aviso = avisos[indexPath.row]

        cell.textLabel?.text = aviso.titulo
        cell.textLabel?.numberOfLines = 0

        cell.textLabel?.font = aviso.leida
            ? .systemFont(ofSize: 16)
            : .boldSystemFont(ofSize: 16)

        cell.detailTextLabel?.text =
            "\(aviso.mensaje)\n\(aviso.fecha.textoCorto)"

        cell.detailTextLabel?.numberOfLines = 0
        cell.detailTextLabel?.font = .systemFont(ofSize: 14)
        cell.detailTextLabel?.textColor = .secondaryLabel

        cell.imageView?.image = UIImage(systemName: aviso.icono)
        cell.imageView?.tintColor = aviso.colorIcono

        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        let aviso = avisos[indexPath.row]

        if !aviso.leida {
            aviso.leida = true
            guardarContexto()
            actualizarResumen()

            tableView.reloadRows(
                at: [indexPath],
                with: .automatic
            )
        }

        tableView.deselectRow(
            at: indexPath,
            animated: true
        )
    }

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

            self.contexto.delete(self.avisos[indexPath.row])
            self.guardarContexto()
            self.cargarAvisos()

            completion(true)
        }

        return UISwipeActionsConfiguration(
            actions: [eliminar]
        )
    }
}
