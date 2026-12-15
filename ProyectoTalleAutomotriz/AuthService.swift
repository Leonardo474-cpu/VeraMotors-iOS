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
        guard authDisponible else {
            completion(.failure(errorConfiguracion()))
            return
        }

        Auth.auth().signIn(
            withEmail: email,
            password: password
        ) { _, error in
            if let error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }

    func cerrarSesion(
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        guard authDisponible else {
            completion(.failure(errorConfiguracion()))
            return
        }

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
        guard authDisponible else {
            completion(.failure(errorConfiguracion()))
            return
        }

        guard let usuario = Auth.auth().currentUser else {
            completion(.failure(APIError.sesionInvalida))
            return
        }

        usuario.getIDToken { token, error in
            if let error {
                completion(.failure(error))
                return
            }

            guard let token else {
                completion(.failure(NSError(
                    domain: "AuthService",
                    code: 2,
                    userInfo: [
                        NSLocalizedDescriptionKey:
                            "No se pudo obtener el token."
                    ]
                )))
                return
            }

            completion(.success(token))
        }
    }

    private func errorConfiguracion() -> Error {
        return NSError(
            domain: "AuthService",
            code: 1,
            userInfo: [
                NSLocalizedDescriptionKey:
                    "Firebase no está configurado."
            ]
        )
    }

    func mensajeInicioSesion(_ error: Error) -> String {
        let errorFirebase = error as NSError

        guard errorFirebase.domain == AuthErrorDomain,
              let codigo = AuthErrorCode(rawValue: errorFirebase.code) else {
            return "No se pudo iniciar sesión. Inténtalo nuevamente."
        }

        switch codigo {
        case .invalidEmail:
            return "Revisa tu correo electrónico."

        case .wrongPassword, .userNotFound, .invalidCredential:
            return "El correo o la contraseña son incorrectos."

        case .userDisabled:
            return "Tu cuenta no está disponible. Contacta con el taller."

        case .networkError:
            return "No se pudo conectar. Revisa tu conexión a internet."

        case .tooManyRequests:
            return "Demasiados intentos. Inténtalo más tarde."

        default:
            return "No se pudo iniciar sesión. Inténtalo nuevamente."
        }
    }
}
