import Foundation

struct Pagina<T: Decodable>: Decodable {

    let items: [T]
    let next_cursor: String?
}
