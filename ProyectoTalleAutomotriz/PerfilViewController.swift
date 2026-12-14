import UIKit

class PerfilViewController: UIViewController {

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
            volverAlLogin()
            return
        }

        AuthService.shared.cerrarSesion { [weak self] resultado in

            DispatchQueue.main.async {
                guard let self else { return }

                switch resultado {
                case .success:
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
