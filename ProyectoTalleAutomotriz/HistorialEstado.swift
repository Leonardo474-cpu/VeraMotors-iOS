import Foundation

struct HistorialEstado: Decodable {

    let id: String
    let estado_anterior: EstadoOrden?
    let estado_nuevo: EstadoOrden
    let fecha: String

    var fechaTexto: String {
        return FechaAPI.mostrar(fecha)
    }

    var fechaRegistro: Date {
        return FechaAPI.convertir(fecha)
            ?? .distantPast
    }
}
