import Foundation

enum FechaAPI {

    static func convertir(_ texto: String) -> Date? {

        let formato = ISO8601DateFormatter()

        formato.formatOptions = [
            .withInternetDateTime,
            .withFractionalSeconds
        ]

        if let fecha = formato.date(from: texto) {
            return fecha
        }

        formato.formatOptions = [
            .withInternetDateTime
        ]

        return formato.date(from: texto)
    }

    static func enviar(_ fecha: Date) -> String {

        let formato = ISO8601DateFormatter()

        formato.formatOptions = [
            .withInternetDateTime
        ]

        return formato.string(from: fecha)
    }

    static func mostrar(_ texto: String) -> String {

        guard let fecha = convertir(texto) else {
            return "Fecha no disponible"
        }

        let formato = DateFormatter()

        formato.locale = Locale(identifier: "es_PE")
        formato.timeZone = TimeZone(identifier: "America/Lima")
        formato.dateFormat = "dd/MM/yyyy - HH:mm"

        return formato.string(from: fecha)
    }
}
