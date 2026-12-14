import Foundation

struct SolicitudCambioContrasena: Encodable {

    let contrasena_actual: String
    let contrasena_nueva: String
}

struct RespuestaCambioContrasena: Decodable {

    let mensaje: String
    let requiere_nuevo_login: Bool
}
