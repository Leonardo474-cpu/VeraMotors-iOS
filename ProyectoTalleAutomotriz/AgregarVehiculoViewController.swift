import UIKit
import CoreData

protocol AgregarVehiculoDelegate: AnyObject {
    func agregarVehiculo(
        marca: String,
        modelo: String,
        placa: String
    )

    func actualizarVehiculo(
        _ vehiculo: VehiculoEntity,
        marca: String,
        modelo: String,
        placa: String
    )
}

class AgregarVehiculoViewController: UIViewController {

    @IBOutlet weak var txtMarca: UITextField!
    @IBOutlet weak var txtModelo: UITextField!
    @IBOutlet weak var txtPlaca: UITextField!

    weak var delegate: AgregarVehiculoDelegate?
    var vehiculoAEditar: VehiculoEntity?

    override func viewDidLoad() {
        super.viewDidLoad()

        if let vehiculoAEditar {
            title = "Editar vehículo"
            txtMarca.text = vehiculoAEditar.marca
            txtModelo.text = vehiculoAEditar.modelo
            txtPlaca.text = vehiculoAEditar.placa
        } else {
            title = "Nuevo vehículo"
        }
    }

    @IBAction func btnGuardar(_ sender: UIButton) {

        let marca = (txtMarca.text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let modelo = (txtModelo.text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let placa = (txtPlaca.text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()

        if marca.isEmpty || modelo.isEmpty || placa.isEmpty {
            mostrarAlerta(
                titulo: "Datos faltantes",
                mensaje: "Completa la marca, el modelo y la placa."
            )
            return
        }

        if let vehiculoAEditar {
            delegate?.actualizarVehiculo(
                vehiculoAEditar,
                marca: marca,
                modelo: modelo,
                placa: placa
            )
        } else {
            delegate?.agregarVehiculo(
                marca: marca,
                modelo: modelo,
                placa: placa
            )
        }

        navigationController?.popViewController(animated: true)
    }
}
