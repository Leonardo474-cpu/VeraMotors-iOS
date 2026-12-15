import Foundation

final class CalificacionService {

    static let shared = CalificacionService()

    private let rutaBase = "/calificaciones/mis-calificaciones"

    private init() {}

    func obtenerCalificaciones(
        completion: @escaping (Result<[Calificacion], Error>) -> Void
    ) {
        APIService.shared.obtenerTodas(
            ruta: rutaBase,
            completion: completion
        )
    }

    func obtenerDetalle(
        id: String,
        completion: @escaping (Result<Calificacion?, Error>) -> Void
    ) {
        APIService.shared.obtener(
            ruta: "\(rutaBase)/\(id)"
        ) { (resultado: Result<Calificacion, Error>) in

            switch resultado {
            case .success(let calificacion):
                completion(.success(calificacion))

            case .failure(let error):
                if let errorAPI = error as? APIError,
                   case .calificacionNoEncontrada = errorAPI {
                    completion(.success(nil))
                } else {
                    completion(.failure(error))
                }
            }
        }
    }

    func registrar(
        solicitud: SolicitudCalificacion,
        completion: @escaping (Result<Calificacion, Error>) -> Void
    ) {
        APIService.shared.enviar(
            ruta: "/calificaciones",
            datos: solicitud,
            completion: completion
        )
    }
}
