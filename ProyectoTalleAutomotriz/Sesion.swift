import Foundation

final class Sesion {

    static let shared = Sesion()

    var usuario: Usuario?

    private init() {}
}
