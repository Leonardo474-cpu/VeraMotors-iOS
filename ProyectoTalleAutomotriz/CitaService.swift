import Foundation

final class CitaService {

    static let shared = CitaService()

    private init() {}

    func obtenerCitas(
        cursor: String? = nil,
        completion: @escaping (Result<Pagina<Cita>, Error>) -> Void
    ) {

        var componentes = URLComponents()

        componentes.path = "/citas/mis-citas"

        componentes.queryItems = [
            URLQueryItem(name: "limit", value: "100")
        ]

        if let cursor {

            componentes.queryItems?.append(
                URLQueryItem(name: "cursor", value: cursor)
            )
        }

        guard let ruta = componentes.string else {

            completion(.failure(APIError.urlInvalida))
            return
        }

        APIService.shared.obtener(
            ruta: ruta,
            completion: completion
        )
    }

    func registrarCita(
        solicitud: SolicitudCita,
        completion: @escaping (Result<Cita, Error>) -> Void
    ) {

        APIService.shared.enviar(
            ruta: "/citas",
            datos: solicitud,
            completion: completion
        )
    }

    func cancelarCita(
        id: String,
        completion: @escaping (Result<Cita, Error>) -> Void
    ) {

        APIService.shared.actualizar(
            ruta: "/citas/\(id)/cancelar",
            completion: completion
        )
    }
}
