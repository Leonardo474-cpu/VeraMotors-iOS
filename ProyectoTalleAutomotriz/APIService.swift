import Foundation

final class APIService {

    static let shared = APIService()

    private let baseURL =
        "https://veramotors-backend.vercel.app/api/v1"

    private let session = URLSession(
        configuration: .ephemeral
    )

    private init() {}

    func obtener<T: Decodable>(
        ruta: String,
        completion: @escaping (Result<T, Error>) -> Void
    ) {

        solicitar(
            ruta: ruta,
            metodo: "GET",
            completion: completion
        )
    }

    func enviar<T: Decodable, B: Encodable>(
        ruta: String,
        datos: B,
        completion: @escaping (Result<T, Error>) -> Void
    ) {

        do {

            let body = try JSONEncoder().encode(datos)

            solicitar(
                ruta: ruta,
                metodo: "POST",
                body: body,
                completion: completion
            )

        } catch {

            DispatchQueue.main.async {
                completion(.failure(error))
            }
        }
    }

    func actualizar<T: Decodable>(
        ruta: String,
        completion: @escaping (Result<T, Error>) -> Void
    ) {

        solicitar(
            ruta: ruta,
            metodo: "PATCH",
            completion: completion
        )
    }

    func cambiarContrasena(
        datos: SolicitudCambioContrasena,
        completion: @escaping (
            Result<RespuestaCambioContrasena, Error>
        ) -> Void
    ) {

        do {

            let body = try JSONEncoder().encode(datos)

            solicitar(
                ruta: "/auth/cambiar-contrasena",
                metodo: "POST",
                body: body,
                completion: completion
            )

        } catch {

            DispatchQueue.main.async {

                completion(.failure(error))
            }
        }
    }

    private func solicitar<T: Decodable>(
        ruta: String,
        metodo: String,
        body: Data? = nil,
        completion: @escaping (Result<T, Error>) -> Void
    ) {

        DispatchQueue.main.async {

            let identificador =
                Sesion.shared.identificador

            self.ejecutar(
                ruta: ruta,
                metodo: metodo,
                body: body
            ) { (resultado: Result<T, Error>) in

                DispatchQueue.main.async {

                    guard identificador ==
                        Sesion.shared.identificador else {

                        completion(.failure(
                            APIError.sesionInvalida
                        ))

                        return
                    }

                    if case .failure(let error) = resultado,
                       let errorAPI = error as? APIError,
                       case .sesionInvalida = errorAPI {

                        Sesion.shared.invalidar()
                    }

                    completion(resultado)
                }
            }
        }
    }

    private func ejecutar<T: Decodable>(
        ruta: String,
        metodo: String,
        body: Data?,
        completion: @escaping (Result<T, Error>) -> Void
    ) {

        AuthService.shared.obtenerToken { resultado in

            switch resultado {

            case .success(let token):

                guard let url = URL(
                    string: self.baseURL + ruta
                ) else {

                    completion(.failure(
                        APIError.urlInvalida
                    ))

                    return
                }

                var request = URLRequest(url: url)

                request.httpMethod = metodo
                request.httpBody = body
                request.timeoutInterval = 30

                request.cachePolicy =
                    .reloadIgnoringLocalCacheData

                request.setValue(
                    "Bearer \(token)",
                    forHTTPHeaderField: "Authorization"
                )

                request.setValue(
                    "application/json",
                    forHTTPHeaderField: "Accept"
                )

                request.setValue(
                    "no-store",
                    forHTTPHeaderField: "Cache-Control"
                )

                if body != nil {

                    request.setValue(
                        "application/json",
                        forHTTPHeaderField: "Content-Type"
                    )
                }

                self.session.dataTask(with: request) {
                    data, response, error in

                    if let error {

                        completion(.failure(
                            self.errorConexion(error)
                        ))

                        return
                    }

                    guard let response =
                        response as? HTTPURLResponse else {

                        completion(.failure(
                            APIError.respuestaInvalida
                        ))

                        return
                    }

                    guard (200...299).contains(
                        response.statusCode
                    ) else {

                        completion(.failure(
                            self.errorHTTP(
                                codigo: response.statusCode,
                                data: data,
                                ruta: ruta
                            )
                        ))

                        return
                    }

                    guard let data else {

                        completion(.failure(
                            APIError.respuestaInvalida
                        ))

                        return
                    }

                    do {

                        let objeto = try JSONDecoder().decode(
                            T.self,
                            from: data
                        )

                        completion(.success(objeto))

                    } catch {

                        completion(.failure(
                            APIError.respuestaInvalida
                        ))
                    }

                }.resume()

            case .failure(let error):

                completion(.failure(
                    self.errorConexion(error)
                ))
            }
        }
    }

    private func errorConexion(
        _ error: Error
    ) -> Error {

        guard let error = error as? URLError else {
            return error
        }

        switch error.code {

        case .notConnectedToInternet,
             .networkConnectionLost,
             .cannotConnectToHost,
             .cannotFindHost,
             .dnsLookupFailed:

            return APIError.sinConexion

        case .timedOut:

            return APIError.tiempoAgotado

        default:

            return APIError.errorComunicacion
        }
    }

    private func errorHTTP(
        codigo: Int,
        data: Data?,
        ruta: String
    ) -> APIError {

        var mensaje: String?

        if let data {

            mensaje = try? JSONDecoder()
                .decode(
                    RespuestaError.self,
                    from: data
                ).detail
        }

        switch codigo {

        case 401:

            if ruta == "/auth/cambiar-contrasena",
               mensaje == "La contraseña actual es incorrecta" {

                return .contrasenaActualIncorrecta
            }

            return .sesionInvalida

        case 403:

            return .accesoDenegado

        case 404:

            if ruta.hasPrefix(
                "/calificaciones/mis-calificaciones/"
            ), mensaje == "Calificación no encontrada" {

                return .calificacionNoEncontrada
            }

            return .mensajeServidor(
                mensaje ?? "No se encontró la información solicitada."
            )

        case 409:

            return .mensajeServidor(
                mensaje ?? "No se pudo completar la operación."
            )

        case 422:

            if ruta == "/auth/cambiar-contrasena",
               let mensaje {

                return .mensajeServidor(mensaje)
            }

            return .datosInvalidos

        case 429:

            return .demasiadasSolicitudes

        case 500...599:

            return .servidorNoDisponible

        default:

            return .errorServidor(codigo)
        }
    }
}

private struct RespuestaError: Decodable {

    let detail: String
}

enum APIError: LocalizedError {

    case urlInvalida
    case respuestaInvalida
    case sesionInvalida
    case contrasenaActualIncorrecta
    case accesoDenegado

    case sinConexion
    case tiempoAgotado
    case errorComunicacion

    case datosInvalidos
    case demasiadasSolicitudes
    case servidorNoDisponible

    case errorServidor(Int)
    case mensajeServidor(String)
    case calificacionNoEncontrada

    var errorDescription: String? {

        switch self {

        case .urlInvalida:
            return "La dirección del servidor no es válida."

        case .respuestaInvalida:
            return "No se pudo procesar la respuesta del servidor."

        case .contrasenaActualIncorrecta:

            return "La contraseña actual es incorrecta."

        case .sesionInvalida:
            return "Tu sesión ha expirado. Inicia sesión nuevamente."

        case .accesoDenegado:
            return "No tienes permiso para acceder."

        case .sinConexion:
            return "No se pudo conectar. Revisa tu conexión a internet."

        case .tiempoAgotado:
            return "El servidor está tardando demasiado. Inténtalo nuevamente."

        case .errorComunicacion:
            return "No se pudo establecer comunicación con el servidor."

        case .datosInvalidos:
            return "Revisa los datos ingresados."

        case .demasiadasSolicitudes:
            return "Demasiados intentos. Inténtalo más tarde."

        case .servidorNoDisponible:
            return "El servicio no está disponible temporalmente."

        case .errorServidor(let codigo):
            return "No se pudo completar la solicitud (\(codigo))."

        case .calificacionNoEncontrada:

            return "Calificación no encontrada."

        case .mensajeServidor(let mensaje):
            return mensaje
        }
    }
}
