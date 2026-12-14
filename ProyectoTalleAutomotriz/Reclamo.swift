import UIKit

struct Reclamo: Decodable {

    let id: String
    let codigo_reclamo: String
    let titulo: String
    let descripcion: String
    let ods_id: String?
    let estado: String
    let created_at: String
    let updated_at: String

    var fechaRegistro: Date {

        return FechaAPI.convertir(created_at)
            ?? .distantPast
    }

    var fechaTexto: String {

        return FechaAPI.mostrar(created_at)
    }

    var estadoTexto: String {

        switch estado {

        case "PENDIENTE":
            return "Pendiente"

        case "EN_PROCESO":
            return "En proceso"

        case "ATENDIDO":
            return "Atendido"

        default:
            return "Estado no disponible"
        }
    }

    var iconoEstado: String {

        switch estado {

        case "PENDIENTE":
            return "clock.fill"

        case "EN_PROCESO":
            return "arrow.trianglehead.clockwise"

        case "ATENDIDO":
            return "checkmark.circle.fill"

        default:
            return "questionmark.circle"
        }
    }

    var colorEstado: UIColor {

        switch estado {

        case "PENDIENTE":
            return .systemOrange

        case "EN_PROCESO":
            return .systemBlue

        case "ATENDIDO":
            return .systemGreen

        default:
            return .systemGray
        }
    }
}

struct SolicitudReclamo: Encodable {

    let titulo: String
    let descripcion: String
    let ods_id: String?
}
