import UIKit

protocol CalificarDelegate: AnyObject {
    func guardarCalificacion(estrellas: Int, comentario: String)
}

class CalificarViewController: UIViewController {

    weak var delegate: CalificarDelegate?

    private var estrellas = 0

    @IBOutlet var btnEstrellas: [UIButton]!
    @IBOutlet weak var txtComentario: UITextView!
    @IBOutlet weak var lblCalificacion: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        pintarEstrellas()
    }

    @IBAction func btnEstella(_ sender: UIButton) {
        estrellas = sender.tag
        pintarEstrellas()
    }

    @IBAction func btnEnviar(_ sender: UIButton) {
        if estrellas == 0 {
            mostrarAlerta(
                titulo: "Dato faltante",
                mensaje: "Selecciona una calificación."
            )
            return
        }

        let comentario = txtComentario.text
            .trimmingCharacters(in: .whitespacesAndNewlines)

        delegate?.guardarCalificacion(
            estrellas: estrellas,
            comentario: comentario
        )

        mostrarAlerta(
            titulo: "¡Gracias!",
            mensaje: "Tu calificación fue enviada."
        ) { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
    }

    private func pintarEstrellas() {
        let opciones = [
            "Selecciona una calificación",
            "Muy mala",
            "Mala",
            "Regular",
            "Buena",
            "Excelente"
        ]

        for boton in btnEstrellas {
            let seleccionada = boton.tag <= estrellas

            boton.configuration?.image = UIImage(
                systemName: seleccionada ? "star.fill" : "star"
            )

            boton.configuration?.preferredSymbolConfigurationForImage =
                UIImage.SymbolConfiguration(pointSize: 26)

            boton.configuration?.baseForegroundColor = .systemOrange
        }

        lblCalificacion.text = opciones[estrellas]
    }
}
