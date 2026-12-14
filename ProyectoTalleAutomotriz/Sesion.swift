import Foundation

extension Notification.Name {

    static let sesionExpirada =
        Notification.Name("sesionExpirada")
}

final class Sesion {

    static let shared = Sesion()

    private(set) var identificador = UUID()

    var usuario: Usuario? {

        didSet {
            identificador = UUID()
        }
    }

    private init() {}

    func invalidar() {

        guard usuario != nil else {
            return
        }

        usuario = nil

        AuthService.shared.cerrarSesion { _ in }

        NotificationCenter.default.post(
            name: .sesionExpirada,
            object: nil
        )
    }
}
