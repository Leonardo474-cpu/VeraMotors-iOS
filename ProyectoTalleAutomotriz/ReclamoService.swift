import Foundation

final class ReclamoService {

    static let shared = ReclamoService()

    private let rutaBase = "/reclamos/mis-reclamos"

    private init() {}

    func obtenerReclamos(
        completion: @escaping (Result<[Reclamo], Error>) -> Void
    ) {
        APIService.shared.obtenerTodas(
            ruta: rutaBase
        ) { (resultado: Result<[Reclamo], Error>) in
            completion(resultado.map { reclamos in
                reclamos.sorted {
                    $0.fechaRegistro > $1.fechaRegistro
                }
            })
        }
    }

    func obtenerDetalle(
        id: String,
        completion: @escaping (Result<Reclamo, Error>) -> Void
    ) {
        APIService.shared.obtener(
            ruta: "\(rutaBase)/\(id)",
            completion: completion
        )
    }

    func registrar(
        solicitud: SolicitudReclamo,
        completion: @escaping (Result<Reclamo, Error>) -> Void
    ) {
        APIService.shared.enviar(
            ruta: "/reclamos",
            datos: solicitud,
            completion: completion
        )
    }
}
