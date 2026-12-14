import UIKit

struct Notificacion: Decodable {

    let id: String
    let tipo: String
    let titulo: String
    let mensaje: String

    let entidad_tipo: String?
    let entidad_id: String?

    let created_at: String
    let fecha_lectura: String?

    let leida: Bool

    var fechaRegistro: Date {

        return FechaAPI.convertir(created_at)
            ?? .distantPast
    }

    var fechaTexto: String {

        return FechaAPI.mostrar(created_at)
    }

    var icono: String {

        if tipo.hasPrefix("orden.") {

            return "car.fill"
        }

        if tipo.hasPrefix("reclamo.") {

            return "bubble.left.fill"
        }

        if tipo.hasPrefix("cita.") {

            return "calendar"
        }

        return "bell.fill"
    }

    var colorIcono: UIColor {

        if leida {

            return .systemGray
        }

        if tipo.hasPrefix("reclamo.") {

            return .systemOrange
        }

        return UIColor(
            red: 49.0 / 255,
            green: 93.0 / 255,
            blue: 136.0 / 255,
            alpha: 1
        )
    }
}
