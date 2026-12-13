import UIKit

class LoginViewController: UIViewController {
    
    @IBOutlet weak var txtCorreo: UITextField!
    @IBOutlet weak var txtContrasena: UITextField!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        txtCorreo.delegate = self
        txtContrasena.delegate = self
        txtContrasena.isSecureTextEntry = true
        txtCorreo.keyboardType = .emailAddress
        txtCorreo.autocapitalizationType = .none
        txtCorreo.autocorrectionType = .no
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(cerrarTeclado))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        txtContrasena.text = ""
    }
    
    @IBAction func btnIngresar(_ sender: UIButton) {
        intentarIngresar()
    }
    
    @objc private func cerrarTeclado() {
        view.endEditing(true)
    }
    
    // Validación local y temporal. Más adelante se reemplaza por la autenticación real (Firebase).
    private func intentarIngresar() {
        let correo = (txtCorreo.text ?? "").trimmingCharacters(in: .whitespaces)
        let clave = txtContrasena.text ?? ""
        
        guard !correo.isEmpty, !clave.isEmpty else {
            mostrarAlerta(titulo: "Campos incompletos",
                          mensaje: "Ingresa tu correo electronico y tu contraseña.")
            return
        }
        guard correo.contains("@"), correo.contains(".") else {
            mostrarAlerta(titulo: "Correo inválido",
                          mensaje: "Revisa el formato de tu correo electrónico.")
            return
        }
        view.endEditing(true)
        performSegue(withIdentifier: "irAPrincipal", sender: nil)
    }
    
}

extension LoginViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == txtCorreo {
            txtContrasena.becomeFirstResponder()
        } else {
            intentarIngresar()
        }
        return true
    }
}
