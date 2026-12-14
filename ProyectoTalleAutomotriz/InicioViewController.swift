import UIKit

class InicioViewController: UIViewController {

    @IBOutlet weak var lblVehiculo: UILabel!
    @IBOutlet weak var lblPlaca: UILabel!
    @IBOutlet weak var lblEstado: UILabel!
    @IBOutlet weak var lblProgreso: UILabel!
    @IBOutlet weak var prgProgreso: UIProgressView!
    @IBOutlet weak var lblActualizacion: UILabel!
    @IBOutlet weak var lblSaludo: UILabel!

    private var cargandoOrden = false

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

        if cargandoOrden {
            return
        }

        cargandoOrden = true

        lblVehiculo.text = "Servicio actual"
        lblEstado.text = "Consultando..."
        lblEstado.textColor = .systemGray

        lblPlaca.isHidden = true
        lblActualizacion.isHidden = true

        lblProgreso.isHidden = true
        prgProgreso.isHidden = true

        OrdenService.shared.obtenerActivas {
            [weak self] resultado in

            guard let self else {
                return
            }

            self.cargandoOrden = false

            switch resultado {

            case .success(let ordenes):

                if let orden = ordenes.first {

                    self.mostrarOrden(orden)

                } else {

                    self.mostrarSinServicio()
                }

            case .failure:

                self.lblVehiculo.text =
                    "Servicio actual"

                self.lblEstado.text =
                    "Consulta no disponible"

                self.lblEstado.textColor =
                    .systemGray
            }
        }
    }

    private func mostrarOrden(_ orden: Orden) {

        lblVehiculo.text = orden.nombreVehiculo

        lblPlaca.isHidden = false

        lblPlaca.text =
            "\(orden.vehiculo.placa) · \(orden.codigo_ods)"

        lblEstado.text = orden.estado_actual.nombre

        lblEstado.textColor = orden.estado_actual.color

        lblActualizacion.isHidden = false

        lblActualizacion.text =
            "Actualizado: \(FechaAPI.mostrar(orden.updated_at))"
    }

    private func mostrarSinServicio() {

        lblVehiculo.text = "Sin servicio activo"

        lblEstado.text = "No tienes órdenes activas"

        lblEstado.textColor = .systemGray

        lblPlaca.isHidden = true

        lblActualizacion.isHidden = true
    }
}
