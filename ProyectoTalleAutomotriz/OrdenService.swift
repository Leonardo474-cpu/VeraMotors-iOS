import Foundation

final class OrdenService {

    static let shared = OrdenService()

    private let rutaBase =
        "/ordenes-servicio/mis-ordenes"

    private init() {}

    func obtenerActivas(
        completion: @escaping (Result<[Orden], Error>) -> Void
    ) {

        obtenerTodas(
            ruta: rutaBase + "/activas"
        ) { (resultado: Result<[Orden], Error>) in

            switch resultado {

            case .success(let ordenes):

                let ordenadas = ordenes.sorted {
                    $0.fechaActualizacion >
                    $1.fechaActualizacion
                }

                completion(.success(ordenadas))

            case .failure(let error):

                completion(.failure(error))
            }
        }
    }

    func obtenerHistorial(
        completion: @escaping (Result<[Orden], Error>) -> Void
    ) {

        obtenerTodas(
            ruta: rutaBase + "/historial"
        ) { (resultado: Result<[Orden], Error>) in

            switch resultado {

            case .success(let ordenes):

                let ordenadas = ordenes.sorted {
                    $0.fechaSalida > $1.fechaSalida
                }

                completion(.success(ordenadas))

            case .failure(let error):

                completion(.failure(error))
            }
        }
    }

    func obtenerDetalle(
        id: String,
        completion: @escaping (Result<Orden, Error>) -> Void
    ) {

        APIService.shared.obtener(
            ruta: "\(rutaBase)/\(id)",
            completion: completion
        )
    }

    func obtenerEstados(
        id: String,
        completion: @escaping (Result<[HistorialEstado], Error>) -> Void
    ) {

        obtenerTodas(
            ruta: "\(rutaBase)/\(id)/estados"
        ) { (resultado: Result<[HistorialEstado], Error>) in

            switch resultado {

            case .success(let estados):

                let ordenados = estados.sorted {
                    $0.fechaRegistro < $1.fechaRegistro
                }

                completion(.success(ordenados))

            case .failure(let error):

                completion(.failure(error))
            }
        }
    }

    func obtenerTodasCliente(
        completion: @escaping (
            Result<[Orden], Error>
        ) -> Void
    ) {

        obtenerTodas(
            ruta: rutaBase
        ) { (resultado: Result<[Orden], Error>) in

            switch resultado {

            case .success(let ordenes):

                let ordenadas = ordenes.sorted {

                    $0.fechaActualizacion >
                    $1.fechaActualizacion
                }

                completion(.success(ordenadas))

            case .failure(let error):

                completion(.failure(error))
            }
        }
    }

    private func obtenerTodas<T: Decodable>(
        ruta: String,
        completion: @escaping (Result<[T], Error>) -> Void
    ) {

        cargarPagina(
            ruta: ruta,
            cursor: nil,
            acumulados: [],
            cursores: [],
            completion: completion
        )
    }

    private func cargarPagina<T: Decodable>(
        ruta: String,
        cursor: String?,
        acumulados: [T],
        cursores: Set<String>,
        completion: @escaping (Result<[T], Error>) -> Void
    ) {

        var componentes = URLComponents()

        componentes.path = ruta

        componentes.queryItems = [
            URLQueryItem(
                name: "limit",
                value: "100"
            )
        ]

        if let cursor {

            componentes.queryItems?.append(
                URLQueryItem(
                    name: "cursor",
                    value: cursor
                )
            )
        }

        guard let direccion = componentes.string else {

            completion(.failure(
                APIError.urlInvalida
            ))

            return
        }

        APIService.shared.obtener(
            ruta: direccion
        ) { (resultado: Result<Pagina<T>, Error>) in

            switch resultado {

            case .success(let pagina):

                let datos = acumulados + pagina.items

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
                        ruta: ruta,
                        cursor: siguiente,
                        acumulados: datos,
                        cursores: visitados,
                        completion: completion
                    )

                } else {

                    completion(.success(datos))
                }

            case .failure(let error):

                completion(.failure(error))
            }
        }
    }
}
