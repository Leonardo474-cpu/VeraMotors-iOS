import UIKit

class PerfilViewController: UIViewController {
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
    }
    
    
    @IBAction func btnCerrarSesion(_ sender: UIButton) {
        let alerta = UIAlertController(title: "Cerrar sesión", message: "¿Seguro que quieres salir de tu cuenta?", preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alerta.addAction(UIAlertAction(title: "Cerrar sesión", style: .destructive){
            [weak self] _ in self?.volverAlLogin()
        })
        present(alerta, animated: true)
    }
    
    private func volverAlLogin() {
        view.window?.rootViewController?.dismiss(animated: true)
    }
    
    /*
    // MARK: - Navigation {} @
    */
    
}
