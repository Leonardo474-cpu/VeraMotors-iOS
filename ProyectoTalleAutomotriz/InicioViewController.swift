import UIKit

class InicioViewController: UIViewController {

    @IBOutlet weak var lblVehiculo: UILabel!
    @IBOutlet weak var lblPlaca: UILabel!
    @IBOutlet weak var lblEstado: UILabel!
    @IBOutlet weak var lblProgreso: UILabel!
    @IBOutlet weak var prgProgreso: UIProgressView!
    @IBOutlet weak var lblActualizacion: UILabel!
    @IBOutlet weak var lblSaludo: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        configurarInterfaz()
        mostrarSaludo()
    }

    private func mostrarSaludo() {

        guard let usuario = Sesion.shared.usuario else {
            lblSaludo.text = "¡Hola!"
            return
        }

        let nombre = usuario.nombre
            .split(separator: " ")
            .first
            .map(String.init) ?? usuario.nombre

        lblSaludo.text = "¡Hola, \(nombre)!"
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        mostrarOrdenActual()
    }

    private func configurarInterfaz() {
        let azul = UIColor(
            red: 49.0 / 255,
            green: 93.0 / 255,
            blue: 136.0 / 255,
            alpha: 1
        )

        view.backgroundColor = UIColor(
            red: 245.0 / 255,
            green: 247.0 / 255,
            blue: 250.0 / 255,
            alpha: 1
        )

        view.tintColor = azul

        VeraMotorsTheme.styleBody(lblVehiculo)
        VeraMotorsTheme.styleCaption(lblPlaca)
        VeraMotorsTheme.styleBody(lblEstado)
        VeraMotorsTheme.styleBody(lblProgreso)
        VeraMotorsTheme.styleCaption(lblActualizacion)

        lblVehiculo.font = .systemFont(
            ofSize: 18,
            weight: .semibold
        )

        lblPlaca.font = .systemFont(ofSize: 13)

        lblEstado.font = .systemFont(
            ofSize: 14,
            weight: .medium
        )

        lblProgreso.font = .systemFont(
            ofSize: 15,
            weight: .semibold
        )

        lblProgreso.textColor = azul
        lblProgreso.textAlignment = .right

        lblActualizacion.font = .systemFont(ofSize: 12)

        prgProgreso.progressTintColor = azul

        prgProgreso.trackTintColor = UIColor(
            red: 203.0 / 255,
            green: 217.0 / 255,
            blue: 233.0 / 255,
            alpha: 1
        )

        prgProgreso.layer.cornerRadius = 3
        prgProgreso.clipsToBounds = true
    }

    private func mostrarOrdenActual() {

        lblVehiculo.text = "Servicio actual"

        lblEstado.text =
            "Consulta temporalmente no disponible"

        lblEstado.textColor = .systemGray

        lblPlaca.text = nil
        lblPlaca.isHidden = true

        lblProgreso.text = nil
        lblProgreso.isHidden = true

        prgProgreso.progress = 0
        prgProgreso.isHidden = true

        lblActualizacion.text = nil
        lblActualizacion.isHidden = true
    }
}
