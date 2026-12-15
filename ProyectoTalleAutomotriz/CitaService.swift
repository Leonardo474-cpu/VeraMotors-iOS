import Foundation

final class CitaService {

    static let shared = CitaService()

    private let rutaBase = "/citas/mis-citas"

    private init() {}

    func obtenerCitas(
        cursor: String? = nil,
        completion: @escaping (Result<Pagina<Cita>, Error>) -> Void
    ) {
        APIService.shared.obtenerPagina(
            ruta: rutaBase,
            cursor: cursor,
            completion: completion
        )
    }

    func obtenerTodas(
        completion: @escaping (Result<[Cita], Error>) -> Void
    ) {
        APIService.shared.obtenerTodas(
            ruta: rutaBase,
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
