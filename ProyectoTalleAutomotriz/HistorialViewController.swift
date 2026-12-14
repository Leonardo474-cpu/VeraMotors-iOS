import UIKit

class HistorialViewController: UIViewController,
    UITableViewDelegate,
    UITableViewDataSource {

    @IBOutlet weak var tblHistorial: UITableView!
    @IBOutlet weak var lblResumen: UILabel!
    @IBOutlet weak var vistaVacia: UIView!

    @IBOutlet weak var lblTituloVacio: UILabel!
    @IBOutlet weak var lblMensajeVacio: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()

        tblHistorial.delegate = self
        tblHistorial.dataSource = self

        mostrarConsultaNoDisponible()
    }

    private func mostrarConsultaNoDisponible() {

        tblHistorial.isHidden = true
        lblResumen.isHidden = true
        vistaVacia.isHidden = false

        lblTituloVacio.text =
            "Historial no disponible"

        lblMensajeVacio.text =
            "Por el momento no podemos consultar tus servicios anteriores."

        tblHistorial.reloadData()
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
            withIdentifier: "HistorialCell",
            for: indexPath
        )
    }
}
