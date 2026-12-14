import UIKit

class DetalleReclamoViewController: UIViewController {

    var reclamo: ReclamoEntity?

    @IBOutlet weak var lblTitulo: UILabel!
    @IBOutlet weak var lblDescripcion: UILabel!
    @IBOutlet weak var lblEstado: UILabel!
    @IBOutlet weak var imgEstado: UIImageView!
    @IBOutlet weak var lblFecha: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Detalle del reclamo"

        guard let reclamo else { return }

        lblTitulo.text = reclamo.titulo
        lblDescripcion.text = reclamo.descripcion
        lblFecha.text = reclamo.fecha.textoCorto

        lblEstado.text = reclamo.estado
        lblEstado.textColor = reclamo.colorEstado

        imgEstado.image = UIImage(systemName: reclamo.iconoEstado)
        imgEstado.tintColor = reclamo.colorEstado
    }
}
