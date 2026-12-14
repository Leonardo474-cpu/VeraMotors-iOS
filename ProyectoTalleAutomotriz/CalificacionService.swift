import Foundation

final class CalificacionService {

    static let shared = CalificacionService()

    private let rutaBase =
        "/calificaciones/mis-calificaciones"

    private init() {}

    func obtenerCalificaciones(
        completion: @escaping (
            Result<[Calificacion], Error>
        ) -> Void
    ) {

        cargarPagina(
            cursor: nil,
            acumulados: [],
            cursores: [],
            completion: completion
        )
    }

    func obtenerDetalle(
        id: String,
        completion: @escaping (
            Result<Calificacion?, Error>
        ) -> Void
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

                    return
                }

                completion(.failure(error))
            }
        }
    }

    func registrar(
        solicitud: SolicitudCalificacion,
        completion: @escaping (
            Result<Calificacion, Error>
        ) -> Void
    ) {

        APIService.shared.enviar(
            ruta: "/calificaciones",
            datos: solicitud,
            completion: completion
        )
    }

    private func cargarPagina(
        cursor: String?,
        acumulados: [Calificacion],
        cursores: Set<String>,
        completion: @escaping (
            Result<[Calificacion], Error>
        ) -> Void
    ) {

        var componentes = URLComponents()

        componentes.path = rutaBase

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

        guard let ruta = componentes.string else {

            completion(.failure(
                APIError.urlInvalida
            ))

            return
        }

        APIService.shared.obtener(
            ruta: ruta
        ) { (resultado: Result<Pagina<Calificacion>, Error>) in

            switch resultado {

            case .success(let pagina):

                let datos =
                    acumulados + pagina.items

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
