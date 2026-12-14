import Foundation

final class ReclamoService {

    static let shared = ReclamoService()

    private let rutaBase =
        "/reclamos/mis-reclamos"

    private init() {}

    func obtenerReclamos(
        completion: @escaping (
            Result<[Reclamo], Error>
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
            Result<Reclamo, Error>
        ) -> Void
    ) {

        APIService.shared.obtener(
            ruta: "\(rutaBase)/\(id)",
            completion: completion
        )
    }

    func registrar(
        solicitud: SolicitudReclamo,
        completion: @escaping (
            Result<Reclamo, Error>
        ) -> Void
    ) {

        APIService.shared.enviar(
            ruta: "/reclamos",
            datos: solicitud,
            completion: completion
        )
    }

    private func cargarPagina(
        cursor: String?,
        acumulados: [Reclamo],
        cursores: Set<String>,
        completion: @escaping (
            Result<[Reclamo], Error>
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
        ) { (resultado: Result<Pagina<Reclamo>, Error>) in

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

                    let ordenados = datos.sorted {

                        $0.fechaRegistro >
                        $1.fechaRegistro
                    }

                    completion(.success(ordenados))
                }

            case .failure(let error):

                completion(.failure(error))
            }
        }
    }
}
