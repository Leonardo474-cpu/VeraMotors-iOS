import Foundation

final class NotificacionService {

    static let shared = NotificacionService()

    private let rutaBase = "/notificaciones/mis-notificaciones"

    private init() {}

    func obtenerNotificaciones(
        soloNoLeidas: Bool = false,
        completion: @escaping (Result<[Notificacion], Error>) -> Void
    ) {
        let parametros = [
            URLQueryItem(
                name: "solo_no_leidas",
                value: soloNoLeidas ? "true" : "false"
            )
        ]

        APIService.shared.obtenerTodas(
            ruta: rutaBase,
            parametros: parametros
        ) { (resultado: Result<[Notificacion], Error>) in
            completion(resultado.map { notificaciones in
                notificaciones.sorted {
                    $0.fechaRegistro > $1.fechaRegistro
                }
            })
        }
    }

    func obtenerDetalle(
        id: String,
        completion: @escaping (Result<Notificacion, Error>) -> Void
    ) {
        APIService.shared.obtener(
            ruta: "\(rutaBase)/\(id)",
            completion: completion
        )
    }

    func marcarLeida(
        id: String,
        completion: @escaping (Result<Notificacion, Error>) -> Void
    ) {
        APIService.shared.actualizar(
            ruta: "/notificaciones/\(id)/leer",
            completion: completion
        )
    }
}
