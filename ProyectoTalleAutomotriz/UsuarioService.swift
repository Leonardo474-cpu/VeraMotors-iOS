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
}
