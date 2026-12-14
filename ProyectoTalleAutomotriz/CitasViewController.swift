import UIKit

class CitasViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource {

    @IBOutlet weak var tblCitas: UITableView!

    private var citas: [Cita] = []
    private var vehiculos: [Vehiculo] = []

    private var proxima: Cita?
    private var otras: [Cita] = []

    private var cargando = false
    private var cancelando = false

    override func viewDidLoad() {
        super.viewDidLoad()

        tblCitas.delegate = self
        tblCitas.dataSource = self
        tblCitas.allowsSelection = true

        let refresh = UIRefreshControl()

        refresh.addTarget(
            self,
            action: #selector(cargarCitas),
            for: .valueChanged
        )

        tblCitas.refreshControl = refresh
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        cargarCitas()
    }

    @objc private func cargarCitas() {

        if cargando || cancelando {
            return
        }

        cargando = true

        citas.removeAll()
        vehiculos.removeAll()

        proxima = nil
        otras.removeAll()

        tblCitas.reloadData()

        mostrarMensaje("Cargando citas...")

        VehiculoService.shared.obtenerTodos {
            [weak self] resultado in

            DispatchQueue.main.async {

                guard let self else { return }

                if case .success(let datos) = resultado {
                    self.vehiculos = datos
                }

                self.cargarPagina()
            }
        }
    }

    private func cargarPagina(
        cursor: String? = nil,
        cursores: Set<String> = []
    ) {

        CitaService.shared.obtenerCitas(
            cursor: cursor
        ) { [weak self] resultado in

            DispatchQueue.main.async {

                guard let self else { return }

                switch resultado {

                case .success(let pagina):

                    self.citas.append(
                        contentsOf: pagina.items
                    )

                    if let siguiente = pagina.next_cursor {

                        if cursores.contains(siguiente) {
                            self.finalizarConError(
                                "No se pudo completar la consulta."
                            )
                            return
                        }

                        var visitados = cursores
                        visitados.insert(siguiente)

                        self.cargarPagina(
                            cursor: siguiente,
                            cursores: visitados
                        )

                    } else {
                        self.organizarCitas()
                    }

                case .failure(let error):

                    self.finalizarConError(
                        error.localizedDescription
                    )
                }
            }
        }
    }

    private func organizarCitas() {

        let ahora = Date()

        let ordenadas = citas.sorted {

            ($0.fechaInicio ?? .distantFuture) <
            ($1.fechaInicio ?? .distantFuture)
        }

        proxima = ordenadas.first {

            $0.estado == "PENDIENTE" &&
            ($0.fechaInicio ?? .distantPast) >= ahora
        }

        otras = ordenadas.filter {
            $0.id != proxima?.id
        }

        cargando = false

        tblCitas.refreshControl?.endRefreshing()
        tblCitas.reloadData()

        if citas.isEmpty {

            mostrarMensaje(
                "No tienes citas programadas.\nContacta con tu taller para coordinar una visita."
            )

        } else {

            tblCitas.backgroundView = nil
        }
    }

    private func mostrarMensaje(_ mensaje: String) {

        let label = UILabel()

        label.text = mensaje
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 15)
        label.numberOfLines = 0

        tblCitas.backgroundView = label
    }

    private func finalizarConError(_ mensaje: String) {

        cargando = false

        citas.removeAll()
        proxima = nil
        otras.removeAll()

        tblCitas.refreshControl?.endRefreshing()
        tblCitas.reloadData()

        mostrarMensaje("No se pudieron cargar las citas.")

        mostrarAlerta(
            titulo: "Error",
            mensaje: mensaje
        )
    }

    private func cita(
        en indexPath: IndexPath
    ) -> Cita? {

        if indexPath.section == 0 {
            return proxima
        }

        return otras[indexPath.row]
    }

    private func nombreVehiculo(
        de cita: Cita
    ) -> String {

        if let vehiculo = vehiculos.first(
            where: { $0.id == cita.vehiculo_id }
        ) {

            return "\(vehiculo.nombreCompleto) · \(vehiculo.placa)"
        }

        return "Vehículo no disponible"
    }

    // MARK: - Tabla

    func numberOfSections(
        in tableView: UITableView
    ) -> Int {

        return 2
    }

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        if section == 0 {
            return proxima == nil ? 0 : 1
        }

        return otras.count
    }

    func tableView(
        _ tableView: UITableView,
        titleForHeaderInSection section: Int
    ) -> String? {

        if section == 0 {
            return proxima == nil ? nil : "Próxima cita"
        }

        return otras.isEmpty ? nil : "Otras citas"
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "CitaCell",
            for: indexPath
        )

        if let cita = cita(en: indexPath) {

            cell.textLabel?.text =
                nombreVehiculo(de: cita)

            cell.detailTextLabel?.text =
                "\(cita.fechaTexto) · \(cita.estadoTexto)"

            cell.imageView?.image = UIImage(
                systemName: cita.iconoEstado
            )

            cell.imageView?.tintColor =
                cita.colorEstado

            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
        }

        if indexPath.section == 0 {

            cell.backgroundColor = UIColor(
                red: 228.0 / 255,
                green: 237.0 / 255,
                blue: 247.0 / 255,
                alpha: 1
            )

        } else {

            cell.backgroundColor = .white
        }

        return cell
    }

    // MARK: - Detalle

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(
            at: indexPath,
            animated: true
        )

        guard let cita = cita(en: indexPath) else {
            return
        }

        let mensaje = """
        \(nombreVehiculo(de: cita))

        Inicio: \(cita.fechaTexto)
        Fin: \(FechaAPI.mostrar(cita.fecha_hora_fin))

        Estado: \(cita.estadoTexto)
        """

        let alerta = UIAlertController(
            title: "Detalle de la cita",
            message: mensaje,
            preferredStyle: .alert
        )

        alerta.addAction(UIAlertAction(
            title: "Cerrar",
            style: .cancel
        ))

        if cita.estado == "PENDIENTE" {

            alerta.addAction(UIAlertAction(
                title: "Cancelar cita",
                style: .destructive
            ) { [weak self] _ in

                self?.confirmarCancelacion(cita)
            })
        }

        present(alerta, animated: true)
    }

    // MARK: - Cancelación

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {

        guard let cita = cita(en: indexPath),
              cita.estado == "PENDIENTE" else {

            return nil
        }

        let accion = UIContextualAction(
            style: .destructive,
            title: "Cancelar"
        ) { [weak self] _, _, completion in

            completion(false)

            self?.confirmarCancelacion(cita)
        }

        let configuracion = UISwipeActionsConfiguration(
            actions: [accion]
        )

        configuracion.performsFirstActionWithFullSwipe = false

        return configuracion
    }

    private func confirmarCancelacion(_ cita: Cita) {

        if cancelando || cargando {
            return
        }

        let alerta = UIAlertController(
            title: "Cancelar cita",
            message: "¿Seguro que deseas cancelar esta cita?",
            preferredStyle: .alert
        )

        alerta.addAction(UIAlertAction(
            title: "Volver",
            style: .cancel
        ))

        alerta.addAction(UIAlertAction(
            title: "Cancelar cita",
            style: .destructive
        ) { [weak self] _ in

            self?.cancelarCita(cita)
        })

        present(alerta, animated: true)
    }

    private func cancelarCita(_ cita: Cita) {

        cancelando = true

        CitaService.shared.cancelarCita(
            id: cita.id
        ) { [weak self] resultado in

            DispatchQueue.main.async {

                guard let self else { return }

                self.cancelando = false

                switch resultado {

                case .success:

                    self.cargarCitas()

                case .failure(let error):

                    self.mostrarAlerta(
                        titulo: "No se pudo cancelar",
                        mensaje: error.localizedDescription
                    )
                }
            }
        }
    }
}
