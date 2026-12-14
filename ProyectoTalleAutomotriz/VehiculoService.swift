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

    func obtenerTodos(
        completion: @escaping (Result<[Vehiculo], Error>) -> Void
    ) {

        cargarPagina(
            acumulados: [],
            cursor: nil,
            cursores: [],
            completion: completion
        )
    }

    private func cargarPagina(
        acumulados: [Vehiculo],
        cursor: String?,
        cursores: Set<String>,
        completion: @escaping (Result<[Vehiculo], Error>) -> Void
    ) {

        obtenerVehiculos(cursor: cursor) { resultado in

            switch resultado {

            case .success(let pagina):

                let vehiculos = acumulados + pagina.items

                if let siguiente = pagina.next_cursor {

                    if cursores.contains(siguiente) {
                        completion(.failure(
                            APIError.respuestaInvalida
                        ))
                        return
                    }

                    var visitados = cursores
                    visitados.insert(siguiente)

                    self.cargarPagina(
                        acumulados: vehiculos,
                        cursor: siguiente,
                        cursores: visitados,
                        completion: completion
                    )

                } else {

                    let ordenados = vehiculos.sorted {
                        $0.nombreCompleto
                            .localizedCaseInsensitiveCompare(
                                $1.nombreCompleto
                            ) == .orderedAscending
                    }

                    completion(.success(ordenados))
                }

            case .failure(let error):

                completion(.failure(error))
            }
        }
    }
}
