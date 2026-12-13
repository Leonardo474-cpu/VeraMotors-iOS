import UIKit
import CoreData

// Punto de acceso común a Core Data: cualquier controlador usa `contexto` y `guardarContexto()`
// sin repetir la línea larga del AppDelegate en cada archivo.
extension UIViewController {

    var contexto: NSManagedObjectContext {
        (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }

    func guardarContexto() {
        do {
            try contexto.save()
        } catch {
            print("Error al guardar en Core Data: \(error.localizedDescription)")
        }
    }
}
