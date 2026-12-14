import UIKit

class AgregarReclamoViewController: UIViewController {

    @IBOutlet weak var txtTitulo: UITextField!
    @IBOutlet weak var txtDescripcion: UITextView!

    @IBOutlet weak var btnSeleccionarOrden: UIButton!
    @IBOutlet weak var lblEstadoOrdenes: UILabel!
    @IBOutlet weak var btnEnviar: UIButton!

    private var ordenes: [Orden] = []

    private var ordenSeleccionada: Orden?

    private var guardando = false

    private var cargandoOrdenes = false

    override func viewDidLoad() {

        super.viewDidLoad()

        title = "Nuevo reclamo"

        btnSeleccionarOrden.showsMenuAsPrimaryAction =
            true

        configurarSelector()

        cargarOrdenes()
    }

    // MARK: - Órdenes

    private func cargarOrdenes() {

        if cargandoOrdenes || guardando {
            return
        }

        cargandoOrdenes = true

        lblEstadoOrdenes.text =
            "Consultando tus órdenes de servicio..."

        btnSeleccionarOrden.isEnabled = false

        let identificador =
            Sesion.shared.identificador

        OrdenService.shared.obtenerTodasCliente {
            [weak self] resultado in

            guard let self else {
                return
            }

            self.cargandoOrdenes = false

            guard identificador ==
                Sesion.shared.identificador else {

                return
            }

            switch resultado {

            case .success(let ordenes):

                self.ordenes = ordenes

                self.lblEstadoOrdenes.text =
                    ordenes.isEmpty
                        ? "No tienes órdenes registradas."
                        : "Puedes asociar una orden si corresponde."

            case .failure:

                self.lblEstadoOrdenes.text =
                    "No se pudieron consultar las órdenes. Puedes registrar un reclamo general."
            }

            self.configurarSelector()

            self.btnSeleccionarOrden.isEnabled =
                !self.guardando
        }
    }

    private func configurarSelector() {

        let ninguna = UIAction(
            title: "Sin orden asociada",
            image: UIImage(systemName: "minus.circle"),
            state: ordenSeleccionada == nil
                ? .on : .off
        ) { [weak self] _ in

            self?.ordenSeleccionada = nil

            self?.configurarSelector()
        }

        var acciones: [UIAction] = [ninguna]

        for orden in ordenes {

            let accion = UIAction(
                title: "\(orden.codigo_ods) · \(orden.vehiculo.placa)",
                subtitle: "\(orden.nombreVehiculo) · \(orden.estado_actual.nombre)",
                image: UIImage(systemName: "car.fill"),
                state: ordenSeleccionada?.id == orden.id
                    ? .on : .off
            ) { [weak self] _ in

                self?.ordenSeleccionada = orden

                self?.configurarSelector()
            }

            acciones.append(accion)
        }

        let actualizar = UIAction(
            title: "Actualizar órdenes",
            image: UIImage(systemName: "arrow.clockwise")
        ) { [weak self] _ in

            self?.cargarOrdenes()
        }

        acciones.append(actualizar)

        btnSeleccionarOrden.menu = UIMenu(
            title: "Orden de servicio",
            children: acciones
        )

        if let orden = ordenSeleccionada {

            btnSeleccionarOrden.configuration?.title =
                "\(orden.codigo_ods) · \(orden.vehiculo.placa)"

        } else {

            btnSeleccionarOrden.configuration?.title =
                "Sin orden asociada"
        }
    }

    // MARK: - Registro

    @IBAction func btnGuardar(_ sender: UIButton) {

        if guardando {
            return
        }

        let titulo = txtTitulo.text?
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            ) ?? ""

        let descripcion = (txtDescripcion.text ?? "")
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        if titulo.isEmpty || descripcion.isEmpty {

            mostrarAlerta(
                titulo: "Datos faltantes",
                mensaje: "Escribe el título y la descripción de tu reclamo."
            )

            return
        }

        if titulo.unicodeScalars.count > 100 {

            mostrarAlerta(
                titulo: "Título demasiado largo",
                mensaje: "El título debe tener como máximo 100 caracteres."
            )

            return
        }

        if descripcion.unicodeScalars.count > 2000 {

            mostrarAlerta(
                titulo: "Descripción demasiado larga",
                mensaje: "La descripción debe tener como máximo 2000 caracteres."
            )

            return
        }

        let solicitud = SolicitudReclamo(
            titulo: titulo,
            descripcion: descripcion,
            ods_id: ordenSeleccionada?.id
        )

        registrarReclamo(solicitud)
    }

    private func registrarReclamo(
        _ solicitud: SolicitudReclamo
    ) {

        guard Sesion.shared.usuario != nil else {
            return
        }

        view.endEditing(true)

        cambiarCarga(true)

        let identificador =
            Sesion.shared.identificador

        ReclamoService.shared.registrar(
            solicitud: solicitud
        ) { [weak self] resultado in

            guard let self,
                  identificador ==
                    Sesion.shared.identificador else {

                return
            }

            switch resultado {

            case .success(let reclamo):

                self.mostrarRegistroExitoso(reclamo)

            case .failure(let error):

                self.cambiarCarga(false)

                self.mostrarAlerta(
                    titulo: "No se pudo registrar",
                    mensaje: error.localizedDescription
                )
            }
        }
    }

    private func cambiarCarga(_ estado: Bool) {

        guardando = estado

        btnEnviar.isEnabled = !estado

        txtTitulo.isEnabled = !estado

        txtDescripcion.isEditable = !estado

        btnSeleccionarOrden.isEnabled =
            !estado && !cargandoOrdenes

        navigationItem.hidesBackButton = estado

        navigationItem.leftBarButtonItem?
            .isEnabled = !estado

        navigationItem.rightBarButtonItem?
            .isEnabled = !estado

        navigationController?
            .interactivePopGestureRecognizer?
            .isEnabled = !estado

        btnEnviar.configuration?
            .showsActivityIndicator = estado

        btnEnviar.configuration?.title =
            estado
                ? "Registrando..."
                : "Registrar reclamo"
    }

    private func mostrarRegistroExitoso(
        _ reclamo: Reclamo
    ) {

        btnEnviar.configuration?
            .showsActivityIndicator = false

        btnEnviar.configuration?.title =
            "Reclamo registrado"

        let alerta = UIAlertController(
            title: "Reclamo registrado",
            message: """
            Tu reclamo fue registrado correctamente.

            Código: \(reclamo.codigo_reclamo)

            Estado: \(reclamo.estadoTexto)
            """,
            preferredStyle: .alert
        )

        alerta.addAction(
            UIAlertAction(
                title: "Aceptar",
                style: .default
            ) { [weak self] _ in

                self?.navigationController?
                    .interactivePopGestureRecognizer?
                    .isEnabled = true

                self?.navigationController?
                    .popViewController(animated: true)
            }
        )

        present(alerta, animated: true)
    }

    @IBAction func btnCancelar(
        _ sender: UIBarButtonItem
    ) {

        if guardando {
            return
        }

        navigationController?
            .popViewController(animated: true)
    }
}
