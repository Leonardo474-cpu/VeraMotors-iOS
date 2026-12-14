import UIKit

class ServiciosViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource {

    @IBOutlet weak var lblVehiculo: UILabel!
    @IBOutlet weak var lblPlaca: UILabel!
    @IBOutlet weak var lblEstado: UILabel!
    @IBOutlet weak var prgProgreso: UIProgressView!
    @IBOutlet weak var lblProgreso: UILabel!
    @IBOutlet weak var lblEtapaActual: UILabel!
    @IBOutlet weak var tblEtapas: UITableView!
    @IBOutlet weak var vistaVacia: UIView!
    @IBOutlet weak var vistaServicio: UIView!

    @IBOutlet weak var lblTituloVacio: UILabel!
    @IBOutlet weak var lblMensajeVacio: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()

        tblEtapas.delegate = self
        tblEtapas.dataSource = self
        tblEtapas.allowsSelection = false

        mostrarConsultaNoDisponible()
    }

    private func mostrarConsultaNoDisponible() {

        vistaServicio.isHidden = true
        vistaVacia.isHidden = false

        lblTituloVacio.text =
            "Seguimiento no disponible"

        lblMensajeVacio.text =
            "Por el momento no podemos consultar el estado de tus servicios."

        tblEtapas.reloadData()
    }

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return 0
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        return tableView.dequeueReusableCell(
            withIdentifier: "EtapaCell",
            for: indexPath
        )
    }

    override func shouldPerformSegue(
        withIdentifier identifier: String,
        sender: Any?
    ) -> Bool {

        if identifier == "mostrarCalificarAtencion" {
            return false
        }

        return super.shouldPerformSegue(
            withIdentifier: identifier,
            sender: sender
        )
    }
}
