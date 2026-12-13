import UIKit
import CoreData

class ServiciosViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, CalificarDelegate {
    @IBOutlet weak var lblVehiculo: UILabel!
    @IBOutlet weak var lblPlaca: UILabel!
    @IBOutlet weak var lblEstado: UILabel!
    @IBOutlet weak var prgProgreso: UIProgressView!
    @IBOutlet weak var lblProgreso: UILabel!
    @IBOutlet weak var lblEtapaActual: UILabel!
    @IBOutlet weak var tblEtapas: UITableView!
    
    private var orden: OrdenServicioEntity?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        tblEtapas.delegate = self
        tblEtapas.dataSource = self
        tblEtapas.allowsSelection = false

        configurarInterfaz()
    }

    private func configurarInterfaz() {
        VeraMotorsTheme.styleScreen(view)
        VeraMotorsTheme.styleBody(lblVehiculo)
        VeraMotorsTheme.styleCaption(lblPlaca)
        VeraMotorsTheme.styleBody(lblEstado)
        VeraMotorsTheme.styleBody(lblEtapaActual)
        VeraMotorsTheme.styleCaption(lblProgreso)
        VeraMotorsTheme.styleProgress(prgProgreso)
        VeraMotorsTheme.styleTable(tblEtapas)

        lblVehiculo.font = .systemFont(
            ofSize: 17,
            weight: .semibold
        )

        tblEtapas.layer.cornerRadius = 14
        tblEtapas.clipsToBounds = true
        tblEtapas.estimatedRowHeight = 64
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        orden = OrdenServicioEntity.actual(en: contexto)
        mostrarOrden()
        tblEtapas.reloadData()
    }

    private func mostrarOrden() {
        guard let orden else {
            lblVehiculo.text = "Sin servicio activo"
            lblPlaca.text = "—"
            lblEstado.text = "Sin órdenes"
            lblEstado.textColor = .systemGray
            prgProgreso.progress = 0
            lblProgreso.text = "Progreso del servicio: 0%"
            lblEtapaActual.text = "Estado actual: —"
            return
        }

        lblVehiculo.text = orden.nombreVehiculo
        lblPlaca.text = "Placa: \(orden.placaVehiculo)"
        lblEstado.text = orden.estadoTexto
        lblEstado.textColor = orden.colorEstado
        prgProgreso.progress = Float(orden.progreso) / 100
        lblProgreso.text = "Progreso del servicio: \(orden.progreso)%"
        lblEtapaActual.text = "Estado actual: \(orden.etapa)"
    }
    
    // MARK: - Línea de tiempo (una fila por etapa)
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return OrdenServicioEntity.etapas.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "EtapaCell", for: indexPath)
        VeraMotorsTheme.styleCell(cell)
        cell.textLabel?.text = OrdenServicioEntity.etapas[indexPath.row]

        if let orden {
            let icono = orden.iconoEtapa(indexPath.row)
            cell.detailTextLabel?.text = orden.textoEtapa(indexPath.row)
            cell.imageView?.image = UIImage(systemName: icono.nombre)
            cell.imageView?.tintColor = icono.color
            let esActual = indexPath.row == orden.indiceEtapa
            cell.textLabel?.font = esActual ? .boldSystemFont(ofSize: 16) : .systemFont(ofSize: 16)
        } else {
            cell.detailTextLabel?.text = "Pendiente"
            cell.imageView?.image = UIImage(systemName: "circle")
            cell.imageView?.tintColor = .systemGray3
        }
        return cell
    }
    
    // MARK: - Navegación a Calificar
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "mostrarCalificarAtencion",
           let destino = segue.destination as? CalificarViewController {
            destino.delegate = self
        }
    }

    // MARK: - CalificarDelegate (este controlador es el dueño de CalificacionEntity)
    func guardarCalificacion(estrellas: Int, comentario: String) {
        let calificacion = CalificacionEntity(context: contexto)
        calificacion.id = UUID()
        calificacion.estrellas = Int16(estrellas)
        calificacion.comentario = comentario
        calificacion.fecha = Date()
        guardarContexto()
    }
    
    // MARK: - Navigation
    
}
