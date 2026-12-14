import UIKit

class AgregarCitaViewController: UIViewController,
    UIPickerViewDelegate,
    UIPickerViewDataSource {

    @IBOutlet weak var pkVehiculo: UIPickerView!
    @IBOutlet weak var dpFecha: UIDatePicker!
    @IBOutlet weak var dpFechaFin: UIDatePicker!
    @IBOutlet weak var txtMotivo: UITextField!
    @IBOutlet weak var btnSolicitar: UIButton!

    private var vehiculos: [Vehiculo] = []
    private var guardando = false

    override func viewDidLoad() {

        super.viewDidLoad()

        title = "Solicitar cita"

        pkVehiculo.delegate = self
        pkVehiculo.dataSource = self

        let zona = TimeZone(
            identifier: "America/Lima"
        )

        dpFecha.timeZone = zona
        dpFechaFin.timeZone = zona

        dpFecha.locale = Locale(identifier: "es_PE")
        dpFechaFin.locale = Locale(identifier: "es_PE")

        let ahora = Date()

        dpFecha.minimumDate = ahora
        dpFecha.date = ahora

        dpFechaFin.minimumDate = ahora
        dpFechaFin.date = ahora

        dpFecha.addTarget(
            self,
            action: #selector(cambiarFecha),
            for: .valueChanged
        )

        btnSolicitar.isEnabled = false

        cargarVehiculos()
    }

    private func cargarVehiculos() {

        btnSolicitar.isEnabled = false

        VehiculoService.shared.obtenerTodos {
            [weak self] resultado in

            DispatchQueue.main.async {

                guard let self else { return }

                switch resultado {

                case .success(let vehiculos):

                    self.vehiculos = vehiculos

                    self.pkVehiculo.reloadAllComponents()

                    self.btnSolicitar.isEnabled =
                        !vehiculos.isEmpty

                    if vehiculos.isEmpty {

                        self.mostrarAlerta(
                            titulo: "Sin vehículos",
                            mensaje: "Tu taller debe registrar un vehículo antes de solicitar una cita."
                        )
                    } else {

                        self.pkVehiculo.selectRow(
                            0,
                            inComponent: 0,
                            animated: false
                        )
                    }

                case .failure(let error):

                    let alerta = UIAlertController(
                        title: "Error",
                        message: error.localizedDescription,
                        preferredStyle: .alert
                    )

                    alerta.addAction(UIAlertAction(
                        title: "Volver",
                        style: .cancel
                    ) { [weak self] _ in

                        self?.navigationController?
                            .popViewController(animated: true)
                    })

                    alerta.addAction(UIAlertAction(
                        title: "Reintentar",
                        style: .default
                    ) { [weak self] _ in

                        self?.cargarVehiculos()
                    })

                    self.present(alerta, animated: true)
                }
            }
        }
    }

    @objc private func cambiarFecha() {

        dpFechaFin.minimumDate = dpFecha.date

        if dpFechaFin.date < dpFecha.date {

            dpFechaFin.date = dpFecha.date
        }
    }

    // MARK: - Picker View

    func numberOfComponents(
        in pickerView: UIPickerView
    ) -> Int {

        return 1
    }

    func pickerView(
        _ pickerView: UIPickerView,
        numberOfRowsInComponent component: Int
    ) -> Int {

        return vehiculos.count
    }

    func pickerView(
        _ pickerView: UIPickerView,
        titleForRow row: Int,
        forComponent component: Int
    ) -> String? {

        let vehiculo = vehiculos[row]

        return "\(vehiculo.nombreCompleto) · \(vehiculo.placa)"
    }

    // MARK: - Registro

    @IBAction func btnGuardar(_ sender: Any) {

        if guardando {
            return
        }

        let posicion = pkVehiculo.selectedRow(
            inComponent: 0
        )

        guard vehiculos.indices.contains(posicion) else {

            mostrarAlerta(
                titulo: "Vehículo requerido",
                mensaje: "Selecciona un vehículo."
            )
            return
        }

        let motivo = txtMotivo.text?
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            ) ?? ""

        if motivo.isEmpty {

            mostrarAlerta(
                titulo: "Dato faltante",
                mensaje: "Indica el motivo de la cita."
            )
            return
        }

        if motivo.count > 2000 {

            mostrarAlerta(
                titulo: "Motivo demasiado largo",
                mensaje: "El motivo debe tener como máximo 2000 caracteres."
            )
            return
        }

        if dpFecha.date < Date() {

            mostrarAlerta(
                titulo: "Fecha inválida",
                mensaje: "Selecciona una fecha y hora futuras."
            )
            return
        }

        if dpFechaFin.date <= dpFecha.date {

            mostrarAlerta(
                titulo: "Horario inválido",
                mensaje: "La hora de fin debe ser posterior a la hora de inicio."
            )
            return
        }

        let vehiculo = vehiculos[posicion]

        let solicitud = SolicitudCita(
            vehiculo_id: vehiculo.id,
            fecha_hora_inicio: FechaAPI.enviar(
                dpFecha.date
            ),
            fecha_hora_fin: FechaAPI.enviar(
                dpFechaFin.date
            ),
            observaciones: motivo
        )

        view.endEditing(true)

        guardando = true
        btnSolicitar.isEnabled = false

        navigationItem.leftBarButtonItem?
            .isEnabled = false

        navigationController?
            .interactivePopGestureRecognizer?
            .isEnabled = false

        CitaService.shared.registrarCita(
            solicitud: solicitud
        ) { [weak self] resultado in

            DispatchQueue.main.async {

                guard let self else { return }

                self.guardando = false
                self.btnSolicitar.isEnabled = true

                self.navigationItem.leftBarButtonItem?
                    .isEnabled = true

                self.navigationController?
                    .interactivePopGestureRecognizer?
                    .isEnabled = true

                switch resultado {

                case .success:

                    let alerta = UIAlertController(
                        title: "Cita solicitada",
                        message: "Tu cita ha sido registrada correctamente.",
                        preferredStyle: .alert
                    )

                    alerta.addAction(UIAlertAction(
                        title: "Aceptar",
                        style: .default
                    ) { [weak self] _ in

                        self?.navigationController?
                            .popViewController(animated: true)
                    })

                    self.present(alerta, animated: true)

                case .failure(let error):

                    self.mostrarAlerta(
                        titulo: "No se pudo solicitar",
                        mensaje: error.localizedDescription
                    )
                }
            }
        }
    }

    @IBAction func btnCancelar(_ sender: Any) {

        if guardando {
            return
        }

        navigationController?
            .popViewController(animated: true)
    }
}
