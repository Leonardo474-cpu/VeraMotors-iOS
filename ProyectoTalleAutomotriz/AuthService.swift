import Foundation
import FirebaseCore
import FirebaseAuth

final class AuthService {

    static let shared = AuthService()

    private init() {}

    var authDisponible: Bool {
        return FirebaseApp.app() != nil
    }

    func iniciarSesion(
        email: String,
        password: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        Auth.auth().signIn(
            withEmail: email,
            password: password
        ) { _, error in

            if let error {
                completion(.failure(error))
                return
            }

            completion(.success(()))
        }
    }

    func cerrarSesion(
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        do {
            try Auth.auth().signOut()
            completion(.success(()))
        } catch {
            completion(.failure(error))
        }
    }

    func obtenerToken(
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        guard authDisponible,
              let usuario = Auth.auth().currentUser else {

            let error = NSError(
                domain: "AuthService",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "No hay una sesión activa."
                ]
            )

            completion(.failure(error))
            return
        }

        usuario.getIDToken { token, error in
            if let error {
                completion(.failure(error))
                return
            }

            guard let token else {
                let error = NSError(
                    domain: "AuthService",
                    code: 2,
                    userInfo: [
                        NSLocalizedDescriptionKey:
                            "No se pudo obtener el token."
                    ]
                )

                completion(.failure(error))
                return
            }

            completion(.success(token))
        }
    }
}
