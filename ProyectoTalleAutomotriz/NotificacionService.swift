import Foundation

final class NotificacionService {

    static let shared = NotificacionService()

    private let rutaBase =
        "/notificaciones/mis-notificaciones"

    private init() {}

    func obtenerNotificaciones(
        soloNoLeidas: Bool = false,
        completion: @escaping (
            Result<[Notificacion], Error>
        ) -> Void
    ) {

        cargarPagina(
            soloNoLeidas: soloNoLeidas,
            cursor: nil,
            acumulados: [],
            cursores: [],
            completion: completion
        )
    }

    func obtenerDetalle(
        id: String,
        completion: @escaping (
            Result<Notificacion, Error>
        ) -> Void
    ) {

        APIService.shared.obtener(
            ruta: "\(rutaBase)/\(id)",
            completion: completion
        )
    }

    func marcarLeida(
        id: String,
        completion: @escaping (
            Result<Notificacion, Error>
        ) -> Void
    ) {

        APIService.shared.actualizar(
            ruta: "/notificaciones/\(id)/leer",
            completion: completion
        )
    }

    private func cargarPagina(
        soloNoLeidas: Bool,
        cursor: String?,
        acumulados: [Notificacion],
        cursores: Set<String>,
        completion: @escaping (
            Result<[Notificacion], Error>
        ) -> Void
    ) {

        var componentes = URLComponents()

        componentes.path = rutaBase

        componentes.queryItems = [

            URLQueryItem(
                name: "limit",
                value: "100"
            ),

            URLQueryItem(
                name: "solo_no_leidas",
                value: soloNoLeidas
                    ? "true"
                    : "false"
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
        ) { (resultado: Result<Pagina<Notificacion>, Error>) in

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
                        soloNoLeidas: soloNoLeidas,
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
