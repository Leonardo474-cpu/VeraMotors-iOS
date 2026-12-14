import UIKit

enum EstadoOrden: String, Codable, CaseIterable {

    case recibido = "RECIBIDO"
    case diagnostico = "DIAGNOSTICO"
    case presupuesto = "PRESUPUESTO"
    case enReparacion = "EN_REPARACION"
    case controlCalidad = "CONTROL_CALIDAD"
    case entregado = "ENTREGADO"

    var nombre: String {

        switch self {

        case .recibido:
            return "Recibido"

        case .diagnostico:
            return "Diagnóstico"

        case .presupuesto:
            return "Presupuesto"

        case .enReparacion:
            return "En reparación"

        case .controlCalidad:
            return "Control de calidad"

        case .entregado:
            return "Entregado"
        }
    }

    var icono: String {

        switch self {

        case .recibido:
            return "car.fill"

        case .diagnostico:
            return "magnifyingglass"

        case .presupuesto:
            return "doc.text"

        case .enReparacion:
            return "wrench.and.screwdriver.fill"

        case .controlCalidad:
            return "checkmark.shield"

        case .entregado:
            return "checkmark.seal.fill"
        }
    }

    var color: UIColor {

        switch self {

        case .recibido:
            return .systemBlue

        case .diagnostico:
            return .systemIndigo

        case .presupuesto:
            return .systemOrange

        case .enReparacion:
            return .systemBlue

        case .controlCalidad:
            return .systemTeal

        case .entregado:
            return .systemGreen
        }
    }

    var terminado: Bool {
        return self == .entregado
    }
}
