import Foundation

struct Calificacion: Decodable {

    let id: String
    let ods_id: String
    let puntuacion: Int
    let comentario: String?
    let created_at: String

    var fechaTexto: String {

        return FechaAPI.mostrar(created_at)
    }

    var estrellasTexto: String {

        let cantidad = max(0, min(5, puntuacion))

        return String(
            repeating: "★",
            count: cantidad
        ) + String(
            repeating: "☆",
            count: 5 - cantidad
        )
    }
}

struct SolicitudCalificacion: Encodable {

    let ods_id: String
    let puntuacion: Int
    let comentario: String?
}
