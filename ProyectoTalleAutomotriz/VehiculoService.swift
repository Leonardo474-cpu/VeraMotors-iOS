import Foundation

final class VehiculoService {

    static let shared = VehiculoService()

    private init() {}

    func obtenerVehiculos(
        cursor: String? = nil,
        completion: @escaping (Result<Pagina<Vehiculo>, Error>) -> Void
    ) {

        var componentes = URLComponents()

        componentes.path = "/vehiculos/mis-vehiculos"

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
}
