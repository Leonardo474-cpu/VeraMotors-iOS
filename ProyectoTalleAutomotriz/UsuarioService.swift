import Foundation

final class UsuarioService {

    static let shared = UsuarioService()

    private init() {}

    func obtenerPerfil(
        completion: @escaping (Result<Usuario, Error>) -> Void
    ) {
        APIService.shared.obtener(
            ruta: "/auth/me",
            completion: completion
        )
    }

    func cambiarContrasena(
        actual: String,
        nueva: String,
        completion: @escaping (
            Result<RespuestaCambioContrasena, Error>
        ) -> Void
    ) {

        let solicitud = SolicitudCambioContrasena(
            contrasena_actual: actual,
            contrasena_nueva: nueva
        )

        APIService.shared.cambiarContrasena(
            datos: solicitud,
            completion: completion
        )
    }
}
