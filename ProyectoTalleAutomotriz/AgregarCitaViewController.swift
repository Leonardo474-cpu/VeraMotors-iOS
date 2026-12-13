import UIKit

protocol AgregarCitaDelegate: AnyObject {
    func agregarCita(fecha: Date, motivo: String)
}

class AgregarCitaViewController: UIViewController {
    
    weak var delegate: AgregarCitaDelegate?
    
    @IBOutlet weak var dpFecha: UIDatePicker!
    @IBOutlet weak var txtMotivo: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Solicitar cita"
        dpFecha.minimumDate = Date()
    }
    
    @IBAction func btnGuardar(_ sender: Any) {
        let motivo = txtMotivo.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        if motivo.isEmpty {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Indica el motivo de la cita.")
            return
        }

        delegate?.agregarCita(fecha: dpFecha.date, motivo: motivo)
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnCancelar(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
    
    
}
