import Foundation

struct PerfilCliente: Decodable {

    let id: String
    let tipo_persona: String
    let documento_identidad: String
    let nombre_razon_social: String
    let email: String?
    let telefono: String?
    let direccion_ubigeo: String?

    var tipoPersonaTexto: String {

        switch tipo_persona {

        case "NATURAL":
            return "Persona natural"

        case "JURIDICA":
            return "Persona jurídica"

        default:
            return "Cliente VeraMotors"
        }
    }
}
