import UIKit

protocol AgregarReclamoDelegate: AnyObject {
    func agregarReclamo(titulo: String, descripcion: String)
}

class AgregarReclamoViewController: UIViewController {

    @IBOutlet weak var txtTitulo: UITextField!
    @IBOutlet weak var txtDescripcion: UITextView!

    weak var delegate: AgregarReclamoDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Nuevo reclamo"
    }

    @IBAction func btnGuardar(_ sender: UIButton) {
        let titulo = txtTitulo.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        let descripcion = txtDescripcion.text
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if titulo.isEmpty || descripcion.isEmpty {
            mostrarAlerta(
                titulo: "Datos faltantes",
                mensaje: "Escribe el título y la descripción de tu reclamo."
            )
            return
        }

        delegate?.agregarReclamo(
            titulo: titulo,
            descripcion: descripcion
        )

        navigationController?.popViewController(animated: true)
    }

    @IBAction func btnCancelar(_ sender: UIBarButtonItem) {
        navigationController?.popViewController(animated: true)
    }
}
