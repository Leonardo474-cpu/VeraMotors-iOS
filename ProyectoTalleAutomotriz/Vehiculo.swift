import Foundation

struct Vehiculo: Codable {

    let id: String
    let tipo_vehiculo: String
    let placa: String
    let marca: String
    let modelo: String
    let anio: Int?
    let color: String?

    var nombreCompleto: String {
        return "\(marca) \(modelo)"
    }
}
