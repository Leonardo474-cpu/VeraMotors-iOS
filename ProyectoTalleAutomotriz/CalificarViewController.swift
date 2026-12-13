import UIKit

protocol CalificarDelegate: AnyObject {
    func guardarCalificacion(estrellas: Int, comentario: String)
}

class CalificarViewController: UIViewController {
    
    weak var delegate: CalificarDelegate?
    private var estrellas = 0
    
    // Las 5 estrellas, conectadas en orden de izquierda a derecha
    @IBOutlet var btnEstrellas: [UIButton]!
    @IBOutlet weak var txtComentario: UITextField!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        pintarEstrellas()
    }
    
    // Las 5 estrellas comparten esta misma acción
    @IBAction func btnEstella(_ sender: UIButton) {
        guard let indice = btnEstrellas.firstIndex(of: sender) else { return }
        estrellas = indice + 1
        pintarEstrellas()
    }
    
    @IBAction func btnEnviar(_ sender: UIButton) {
        if estrellas == 0 {
            mostrarAlerta(titulo: "Dato faltante", mensaje: "Toca las estrellas para calificar la atención.")
            return
        }

        // Comentario opcional: si está vacío se guarda ""
        let comentario = txtComentario?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        delegate?.guardarCalificacion(estrellas: estrellas, comentario: comentario)

        mostrarAlerta(titulo: "¡Gracias!", mensaje: "Tu calificación fue enviada.") { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        
    }
    
    // Las estrellas son botones con texto que selecioné del declado de mac jeje eso aquí si se puede a comparación de Android profe :P
    private func pintarEstrellas() {
        for (indice, boton) in btnEstrellas.enumerated() {
            boton.configuration?.title = indice < estrellas ? "★" : "☆"
            boton.configuration?.baseForegroundColor = .systemYellow
        }
    }
    
}
