import Foundation

final class OrdenService {

    static let shared = OrdenService()

    private let rutaBase = "/ordenes-servicio/mis-ordenes"

    private init() {}

    func obtenerActivas(
        completion: @escaping (Result<[Orden], Error>) -> Void
    ) {
        APIService.shared.obtenerTodas(
            ruta: rutaBase + "/activas"
        ) { (resultado: Result<[Orden], Error>) in
            completion(resultado.map { ordenes in
                ordenes.sorted {
                    $0.fechaActualizacion > $1.fechaActualizacion
                }
            })
        }
    }

    func obtenerHistorial(
        completion: @escaping (Result<[Orden], Error>) -> Void
    ) {
        APIService.shared.obtenerTodas(
            ruta: rutaBase + "/historial"
        ) { (resultado: Result<[Orden], Error>) in
            completion(resultado.map { ordenes in
                ordenes.sorted {
                    $0.fechaSalida > $1.fechaSalida
                }
            })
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
        APIService.shared.obtenerTodas(
            ruta: "\(rutaBase)/\(id)/estados"
        ) { (resultado: Result<[HistorialEstado], Error>) in
            completion(resultado.map { estados in
                estados.sorted {
                    $0.fechaRegistro < $1.fechaRegistro
                }
            })
        }
    }

    func obtenerTodasCliente(
        completion: @escaping (Result<[Orden], Error>) -> Void
    ) {
        APIService.shared.obtenerTodas(
            ruta: rutaBase
        ) { (resultado: Result<[Orden], Error>) in
            completion(resultado.map { ordenes in
                ordenes.sorted {
                    $0.fechaActualizacion > $1.fechaActualizacion
                }
            })
        }
    }
}
