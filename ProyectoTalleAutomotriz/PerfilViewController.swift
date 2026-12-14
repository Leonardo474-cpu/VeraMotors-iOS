import UIKit

class PerfilViewController: UIViewController {

    @IBOutlet weak var lblCuenta: UILabel!
    @IBOutlet weak var lblNombre: UILabel!
    @IBOutlet weak var lblCorreo: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        mostrarPerfil()
    }

    private func mostrarPerfil() {

        guard let usuario = Sesion.shared.usuario else {
            lblCuenta.text = "Mi cuenta"
            lblNombre.text = "No disponible"
            lblCorreo.text = "No disponible"
            return
        }

        lblCuenta.text = usuario.nombre
        lblNombre.text = usuario.nombre
        lblCorreo.text = usuario.email
    }

    @IBAction func btnCerrarSesion(_ sender: UIButton) {

        let alerta = UIAlertController(
            title: "Cerrar sesión",
            message: "¿Seguro que quieres salir de tu cuenta?",
            preferredStyle: .alert
        )

        alerta.addAction(UIAlertAction(
            title: "Cancelar",
            style: .cancel
        ))

        alerta.addAction(UIAlertAction(
            title: "Cerrar sesión",
            style: .destructive
        ) { [weak self] _ in
            self?.cerrarSesion()
        })

        present(alerta, animated: true)
    }

    private func cerrarSesion() {

        guard AuthService.shared.authDisponible else {
            Sesion.shared.usuario = nil
            volverAlLogin()
            return
        }

        AuthService.shared.cerrarSesion {
            [weak self] resultado in

            DispatchQueue.main.async {
                guard let self else { return }

                switch resultado {

                case .success:
                    Sesion.shared.usuario = nil
                    self.volverAlLogin()

                case .failure:
                    self.mostrarAlerta(
                        titulo: "Error",
                        mensaje: "No se pudo cerrar la sesión."
                    )
                }
            }
        }
    }

    private func volverAlLogin() {

        view.window?.rootViewController?.dismiss(
            animated: true
        )
    }
}
