import UIKit

//cualquier controlador puede mostrar una alerta simple, ya que es una extensión compartida.
extension UIViewController {
    
    //alAceptar se ejecuta cuando el usuario toca el boton.
    
    func mostrarAlerta(titulo: String, mensaje: String, alAceptar: (() -> Void)? = nil) {
        let alerta = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default) { _ in
            alAceptar?()
        })
        present(alerta, animated: true)
    }
    
}
