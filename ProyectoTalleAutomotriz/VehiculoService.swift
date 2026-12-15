import Foundation

final class VehiculoService {

    static let shared = VehiculoService()

    private let rutaBase = "/vehiculos/mis-vehiculos"

    private init() {}

    func obtenerVehiculos(
        cursor: String? = nil,
        completion: @escaping (Result<Pagina<Vehiculo>, Error>) -> Void
    ) {
        APIService.shared.obtenerPagina(
            ruta: rutaBase,
            cursor: cursor,
            completion: completion
        )
    }

    func obtenerTodos(
        completion: @escaping (Result<[Vehiculo], Error>) -> Void
    ) {
        APIService.shared.obtenerTodas(
            ruta: rutaBase
        ) { (resultado: Result<[Vehiculo], Error>) in
            completion(resultado.map { vehiculos in
                vehiculos.sorted {
                    $0.nombreCompleto.localizedCaseInsensitiveCompare(
                        $1.nombreCompleto
                    ) == .orderedAscending
                }
            })
        }
    }
}
