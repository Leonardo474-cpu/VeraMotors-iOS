import Foundation

final class APIService {

    static let shared = APIService()

    private let baseURL =
        "https://veramotors-backend.vercel.app/api/v1"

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
            completion(.failure(error))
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

    private func solicitar<T: Decodable>(
        ruta: String,
        metodo: String,
        body: Data? = nil,
        completion: @escaping (Result<T, Error>) -> Void
    ) {

        AuthService.shared.obtenerToken { resultado in

            switch resultado {

            case .success(let token):

                guard let url = URL(
                    string: self.baseURL + ruta
                ) else {
                    completion(.failure(APIError.urlInvalida))
                    return
                }

                var request = URLRequest(url: url)

                request.httpMethod = metodo
                request.httpBody = body
                request.timeoutInterval = 30

                request.setValue(
                    "Bearer \(token)",
                    forHTTPHeaderField: "Authorization"
                )

                request.setValue(
                    "application/json",
                    forHTTPHeaderField: "Accept"
                )

                if body != nil {
                    request.setValue(
                        "application/json",
                        forHTTPHeaderField: "Content-Type"
                    )
                }

                URLSession.shared.dataTask(with: request) {
                    data, response, error in

                    if let error {
                        completion(.failure(error))
                        return
                    }

                    guard let response =
                        response as? HTTPURLResponse else {

                        completion(.failure(
                            APIError.respuestaInvalida
                        ))
                        return
                    }

                    switch response.statusCode {

                    case 200...299:
                        break

                    case 401:
                        completion(.failure(
                            APIError.sesionInvalida
                        ))
                        return

                    case 403:
                        completion(.failure(
                            APIError.accesoDenegado
                        ))
                        return

                    default:

                        var mensaje: String?

                        if let data {
                            mensaje = try? JSONDecoder()
                                .decode(
                                    RespuestaError.self,
                                    from: data
                                ).detail
                        }

                        if let mensaje {
                            completion(.failure(
                                APIError.mensajeServidor(mensaje)
                            ))
                        } else {
                            completion(.failure(
                                APIError.errorServidor(
                                    response.statusCode
                                )
                            ))
                        }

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
                        completion(.failure(error))
                    }

                }.resume()

            case .failure(let error):

                completion(.failure(error))
            }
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
    case accesoDenegado
    case errorServidor(Int)
    case mensajeServidor(String)

    var errorDescription: String? {

        switch self {

        case .urlInvalida:
            return "La dirección del servidor no es válida."

        case .respuestaInvalida:
            return "No se recibió una respuesta válida."

        case .sesionInvalida:
            return "Tu sesión no es válida."

        case .accesoDenegado:
            return "No tienes permiso para acceder."

        case .errorServidor(let codigo):
            return "Error del servidor (\(codigo))."

        case .mensajeServidor(let mensaje):
            return mensaje
        }
    }
}
