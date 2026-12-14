import UIKit

class AvisosViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource {

    @IBOutlet weak var tblAvisos: UITableView!
    @IBOutlet weak var lblResumen: UILabel!
    @IBOutlet weak var vistaVacia: UIView!

    @IBOutlet weak var lblTituloVacio: UILabel!
    @IBOutlet weak var lblMensajeVacio: UILabel!

    @IBOutlet weak var filtroAvisos: UISegmentedControl!
    @IBOutlet weak var btnActualizar: UIButton!

    private var avisos: [Notificacion] = []

    private var avisosVisibles: [Notificacion] = []

    private var cargando = false

    private var consultandoDetalle = false

    override func viewDidLoad() {

        super.viewDidLoad()

        tblAvisos.delegate = self
        tblAvisos.dataSource = self

        tblAvisos.rowHeight =
            UITableView.automaticDimension

        tblAvisos.estimatedRowHeight = 90

        filtroAvisos.selectedSegmentIndex = 0

        let refresh = UIRefreshControl()

        refresh.addTarget(
            self,
            action: #selector(cargarAvisos),
            for: .valueChanged
        )

        tblAvisos.refreshControl = refresh
    }

    override func viewWillAppear(_ animated: Bool) {

        super.viewWillAppear(animated)

        cargarAvisos()
    }

    // MARK: - Consulta

    @IBAction func btnActualizarAvisos(
        _ sender: UIButton
    ) {

        cargarAvisos()
    }

    @objc private func cargarAvisos() {

        if cargando || consultandoDetalle {

            tblAvisos.refreshControl?
                .endRefreshing()

            return
        }

        guard Sesion.shared.usuario != nil else {

            tblAvisos.refreshControl?
                .endRefreshing()

            return
        }

        cambiarCarga(true)

        avisos.removeAll()

        avisosVisibles.removeAll()

        tblAvisos.reloadData()

        tabBarItem.badgeValue = nil

        lblResumen.text =
            "Consultando notificaciones..."

        mostrarMensaje(
            titulo: "Consultando avisos",
            mensaje: "Obteniendo tus notificaciones..."
        )

        let identificador =
            Sesion.shared.identificador

        NotificacionService.shared.obtenerNotificaciones {
            [weak self] resultado in

            guard let self else {
                return
            }

            self.cambiarCarga(false)

            self.tblAvisos.refreshControl?
                .endRefreshing()

            guard identificador ==
                Sesion.shared.identificador else {

                return
            }

            switch resultado {

            case .success(let avisos):

                self.avisos = avisos

                self.actualizarResumen()

                self.aplicarFiltro()

            case .failure(let error):

                self.lblResumen.text =
                    "Consulta no disponible"

                self.mostrarMensaje(
                    titulo: "No se pudieron cargar los avisos",
                    mensaje: error.localizedDescription
                )
            }
        }
    }

    private func cambiarCarga(_ estado: Bool) {

        cargando = estado

        btnActualizar.isEnabled =
            !estado && !consultandoDetalle

        filtroAvisos.isEnabled =
            !estado && !consultandoDetalle

        btnActualizar.configuration?
            .showsActivityIndicator = estado
    }

    // MARK: - Filtros

    @IBAction func cambiarFiltro(
        _ sender: UISegmentedControl
    ) {

        if cargando || consultandoDetalle {
            return
        }

        aplicarFiltro()
    }

    private func aplicarFiltro() {

        if filtroAvisos.selectedSegmentIndex == 1 {

            avisosVisibles = avisos.filter {
                !$0.leida
            }

        } else {

            avisosVisibles = avisos
        }

        if avisosVisibles.isEmpty {

            if filtroAvisos.selectedSegmentIndex == 1 {

                mostrarMensaje(
                    titulo: "Estás al día",
                    mensaje: "No tienes notificaciones pendientes de lectura."
                )

            } else {

                mostrarMensaje(
                    titulo: "Sin notificaciones",
                    mensaje: "Aquí aparecerán las novedades de tus servicios y reclamos."
                )
            }

        } else {

            vistaVacia.isHidden = true

            tblAvisos.isHidden = false
        }

        tblAvisos.reloadData()
    }

    private func actualizarResumen() {

        let pendientes = avisos.filter {
            !$0.leida
        }.count

        if pendientes == 0 {

            lblResumen.text = "Estás al día"

            tabBarItem.badgeValue = nil

        } else if pendientes == 1 {

            lblResumen.text =
                "1 notificación sin leer"

            tabBarItem.badgeValue = "1"

        } else {

            lblResumen.text =
                "\(pendientes) notificaciones sin leer"

            tabBarItem.badgeValue =
                pendientes > 99
                    ? "99+"
                    : "\(pendientes)"
        }
    }

    private func mostrarMensaje(
        titulo: String,
        mensaje: String
    ) {

        vistaVacia.isHidden = false

        tblAvisos.isHidden = true

        lblTituloVacio.text = titulo

        lblMensajeVacio.text = mensaje
    }

    // MARK: - Tabla

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return avisosVisibles.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "AvisoCell",
            for: indexPath
        )

        let aviso = avisosVisibles[indexPath.row]

        cell.textLabel?.text =
            aviso.titulo

        cell.textLabel?.numberOfLines = 0

        cell.textLabel?.font =
            aviso.leida
                ? .systemFont(ofSize: 16)
                : .boldSystemFont(ofSize: 16)

        cell.detailTextLabel?.text =
            "\(aviso.mensaje)\n\(aviso.fechaTexto)"

        cell.detailTextLabel?.numberOfLines = 3

        cell.detailTextLabel?.font =
            .systemFont(ofSize: 14)

        cell.detailTextLabel?.textColor =
            .secondaryLabel

        cell.imageView?.image =
            UIImage(systemName: aviso.icono)

        cell.imageView?.tintColor =
            aviso.colorIcono

        cell.backgroundColor =
            aviso.leida
                ? .systemBackground
                : UIColor(
                    red: 236.0 / 255,
                    green: 242.0 / 255,
                    blue: 249.0 / 255,
                    alpha: 1
                )

        cell.accessoryType =
            .disclosureIndicator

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

        if cargando || consultandoDetalle {
            return
        }

        let aviso = avisosVisibles[indexPath.row]

        consultarDetalle(id: aviso.id)
    }

    private func consultarDetalle(
        id: String
    ) {

        consultandoDetalle = true

        btnActualizar.isEnabled = false

        filtroAvisos.isEnabled = false

        let identificador =
            Sesion.shared.identificador

        NotificacionService.shared.obtenerDetalle(
            id: id
        ) { [weak self] resultado in

            guard let self,
                  identificador ==
                    Sesion.shared.identificador else {

                return
            }

            switch resultado {

            case .success(let aviso):

                self.actualizarAviso(aviso)

                if self.viewIfLoaded?.window == nil {

                    self.finalizarConsulta()

                    return
                }

                if aviso.leida {

                    self.finalizarConsulta()

                    self.mostrarDetalle(aviso)

                } else {

                    self.marcarComoLeida(
                        aviso,
                        identificador: identificador
                    )
                }

            case .failure(let error):

                self.finalizarConsulta()

                if self.viewIfLoaded?.window != nil {

                    self.mostrarAlerta(
                        titulo: "No se pudo consultar",
                        mensaje: error.localizedDescription
                    )
                }
            }
        }
    }

    private func marcarComoLeida(
        _ aviso: Notificacion,
        identificador: UUID
    ) {

        NotificacionService.shared.marcarLeida(
            id: aviso.id
        ) { [weak self] resultado in

            guard let self,
                  identificador ==
                    Sesion.shared.identificador else {

                return
            }

            self.finalizarConsulta()

            switch resultado {

            case .success(let actualizado):

                self.actualizarAviso(actualizado)

                if self.viewIfLoaded?.window != nil {

                    self.mostrarDetalle(actualizado)
                }

            case .failure:

                if self.viewIfLoaded?.window != nil {

                    self.mostrarDetalle(
                        aviso,
                        advertencia: "No se pudo confirmar la lectura de esta notificación."
                    )
                }
            }
        }
    }

    private func finalizarConsulta() {

        consultandoDetalle = false

        btnActualizar.isEnabled = !cargando

        filtroAvisos.isEnabled = !cargando
    }

    private func actualizarAviso(
        _ aviso: Notificacion
    ) {

        if let indice = avisos.firstIndex(
            where: { $0.id == aviso.id }
        ) {

            avisos[indice] = aviso
        }

        actualizarResumen()

        aplicarFiltro()
    }

    private func mostrarDetalle(
        _ aviso: Notificacion,
        advertencia: String? = nil
    ) {

        var mensaje = """
        \(aviso.mensaje)

        Recibida: \(aviso.fechaTexto)
        """

        if let fecha = aviso.fecha_lectura {

            mensaje +=
                "\nLeída: \(FechaAPI.mostrar(fecha))"
        }

        if let advertencia {

            mensaje +=
                "\n\n\(advertencia)"
        }

        let alerta = UIAlertController(
            title: aviso.titulo,
            message: mensaje,
            preferredStyle: .alert
        )

        alerta.addAction(
            UIAlertAction(
                title: "Cerrar",
                style: .default
            )
        )

        present(alerta, animated: true)
    }
}
