import UIKit

class DetalleReclamoViewController: UIViewController {
    
    var reclamo: ReclamoEntity?
    
    @IBOutlet weak var lblTitulo: UILabel!
    @IBOutlet weak var lblDescripcion: UILabel!
    @IBOutlet weak var lblEstado: UILabel!
    @IBOutlet weak var imgEstado: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Detalle del reclamo"
        lblTitulo.numberOfLines = 0
        lblDescripcion.numberOfLines = 0

        guard let reclamo else { return }
        lblTitulo.text = reclamo.titulo
        lblDescripcion.text = reclamo.descripcion
        lblEstado.text = "Estado: \(reclamo.estado)"
        lblEstado.textColor = reclamo.colorEstado
        imgEstado.image = UIImage(systemName: reclamo.iconoEstado)
        imgEstado.tintColor = reclamo.colorEstado
        
    }
    
}
