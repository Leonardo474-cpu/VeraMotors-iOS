import UIKit

class DetalleReclamoViewController: UIViewController {

    var reclamo: Reclamo?

    @IBOutlet weak var lblTitulo: UILabel!
    @IBOutlet weak var lblDescripcion: UILabel!
    @IBOutlet weak var lblEstado: UILabel!
    @IBOutlet weak var imgEstado: UIImageView!
    @IBOutlet weak var lblFecha: UILabel!

    @IBOutlet weak var lblCodigo: UILabel!
    @IBOutlet weak var lblOrdenAsociada: UILabel!
    @IBOutlet weak var lblActualizacion: UILabel!
    @IBOutlet weak var lblEstadoConsulta: UILabel!

    private var cargando = false

    override func viewDidLoad() {

        super.viewDidLoad()

        title = "Detalle del reclamo"

        navigationItem.rightBarButtonItem =
            UIBarButtonItem(
                barButtonSystemItem: .refresh,
                target: self,
                action: #selector(cargarDetalle)
            )

        guard let reclamo else {

            lblEstadoConsulta.text =
                "Reclamo no disponible"

            lblEstadoConsulta.isHidden = false

            return
        }

        mostrarReclamo(reclamo)

        cargarDetalle()
    }

    @objc private func cargarDetalle() {

        guard !cargando,
              let reclamo else {

            return
        }

        cargando = true

        navigationItem.rightBarButtonItem?
            .isEnabled = false

        lblEstadoConsulta.isHidden = false

        lblEstadoConsulta.text =
            "Actualizando información..."

        lblEstadoConsulta.textColor =
            .systemGray

        let identificador =
            Sesion.shared.identificador

        ReclamoService.shared.obtenerDetalle(
            id: reclamo.id
        ) { [weak self] resultado in

            guard let self else {
                return
            }

            self.cargando = false

            self.navigationItem.rightBarButtonItem?
                .isEnabled = true

            guard identificador ==
                Sesion.shared.identificador else {

                return
            }

            switch resultado {

            case .success(let reclamo):

                self.reclamo = reclamo

                self.mostrarReclamo(reclamo)

                self.lblEstadoConsulta.isHidden =
                    true

            case .failure(let error):

                self.lblEstadoConsulta.isHidden =
                    false

                self.lblEstadoConsulta.text =
                    "No se pudo actualizar. Se muestran los datos consultados anteriormente.\n\(error.localizedDescription)"

                self.lblEstadoConsulta.textColor =
                    .systemOrange
            }
        }
    }

    private func mostrarReclamo(
        _ reclamo: Reclamo
    ) {

        lblTitulo.text =
            reclamo.titulo

        lblDescripcion.text =
            reclamo.descripcion

        lblFecha.text =
            "Registrado: \(reclamo.fechaTexto)"

        lblEstado.text =
            reclamo.estadoTexto

        lblEstado.textColor =
            reclamo.colorEstado

        imgEstado.image = UIImage(
            systemName: reclamo.iconoEstado
        )

        imgEstado.tintColor =
            reclamo.colorEstado

        lblCodigo.text =
            "Código: \(reclamo.codigo_reclamo)"

        lblActualizacion.text =
            "Actualizado: \(FechaAPI.mostrar(reclamo.updated_at))"

        lblEstadoConsulta.isHidden = true

        mostrarOrdenAsociada(reclamo.ods_id)
    }

    private func mostrarOrdenAsociada(
        _ id: String?
    ) {

        guard let id else {

            lblOrdenAsociada.text =
                "Sin orden asociada"

            return
        }

        lblOrdenAsociada.text =
            "Consultando orden asociada..."

        let identificador =
            Sesion.shared.identificador

        OrdenService.shared.obtenerDetalle(
            id: id
        ) { [weak self] resultado in

            guard let self,
                  identificador ==
                    Sesion.shared.identificador,
                  self.reclamo?.ods_id == id else {

                return
            }

            switch resultado {

            case .success(let orden):

                self.lblOrdenAsociada.text =
                    "Orden: \(orden.codigo_ods) · \(orden.vehiculo.placa)"

            case .failure:

                self.lblOrdenAsociada.text =
                    "Orden asociada no disponible"
            }
        }
    }
}
