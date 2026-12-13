import UIKit
import CoreData

class InicioViewController: UIViewController {
    @IBOutlet weak var lblVehiculo: UILabel!
    @IBOutlet weak var lblPlaca: UILabel!
    @IBOutlet weak var lblEstado: UILabel!
    @IBOutlet weak var lblProgreso: UILabel!
    @IBOutlet weak var prgProgreso: UIProgressView!
    @IBOutlet weak var lblActualizacion: UILabel!
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        mostrarOrdenActual()
    }

    private func mostrarOrdenActual() {
        guard let orden = OrdenServicioEntity.actual(en: contexto) else {
            lblVehiculo.text = "Sin servicio activo"
            lblPlaca.text = "—"
            lblEstado.text = "Sin órdenes"
            lblEstado.textColor = .systemGray
            lblProgreso.text = "Progreso del servicio: 0%"
            prgProgreso.progress = 0
            lblActualizacion.text = "Última actualización: —"
            return
        }

        lblVehiculo.text = orden.nombreVehiculo
        lblPlaca.text = orden.placaVehiculo
        lblEstado.text = orden.estadoTexto
        lblEstado.textColor = orden.colorEstado
        lblProgreso.text = "Progreso del servicio: \(orden.progreso)%"
        prgProgreso.progress = Float(orden.progreso) / 100
        lblActualizacion.text = "Última actualización: \(orden.ultimaActualizacion.textoCorto)"
    }
    
}
