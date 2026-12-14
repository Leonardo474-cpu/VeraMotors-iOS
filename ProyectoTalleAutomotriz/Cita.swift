import UIKit

struct Cita: Decodable {

    let id: String
    let vehiculo_id: String?
    let fecha_hora_inicio: String
    let fecha_hora_fin: String
    let estado: String

    var fechaInicio: Date? {
        return FechaAPI.convertir(fecha_hora_inicio)
    }

    var fechaTexto: String {
        return FechaAPI.mostrar(fecha_hora_inicio)
    }

    var estadoTexto: String {

        switch estado {

        case "PENDIENTE":
            return "Pendiente"

        case "ATENDIDA":
            return "Atendida"

        case "CANCELADA":
            return "Cancelada"

        default:
            return estado
        }
    }

    var iconoEstado: String {

        switch estado {

        case "PENDIENTE":
            return "clock"

        case "ATENDIDA":
            return "checkmark.circle.fill"

        case "CANCELADA":
            return "xmark.circle.fill"

        default:
            return "calendar"
        }
    }

    var colorEstado: UIColor {

        switch estado {

        case "PENDIENTE":
            return .systemOrange

        case "ATENDIDA":
            return .systemGreen

        case "CANCELADA":
            return .systemRed

        default:
            return .systemGray
        }
    }
}

struct SolicitudCita: Encodable {

    let vehiculo_id: String
    let fecha_hora_inicio: String
    let fecha_hora_fin: String
    let observaciones: String?
}
