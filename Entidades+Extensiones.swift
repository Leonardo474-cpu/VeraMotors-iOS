import UIKit
import CoreData

// MARK: - Fecha
extension Date {
    var textoCorto: String {
        let formato = DateFormatter()
        formato.locale = Locale(identifier: "es_PE")
        formato.dateFormat = "dd MMM yyyy, h:mm a"
        return formato.string(from: self)
    }
}

// MARK: - Vehículo
extension VehiculoEntity {
    var nombreCompleto: String { "\(marca) \(modelo)" }
}

// MARK: - Orden de servicio
extension OrdenServicioEntity {

    static let etapas = ["Recepción", "Diagnóstico", "Repuestos", "Reparación", "Control de calidad", "Entrega"]

    var indiceEtapa: Int { Self.etapas.firstIndex(of: etapa) ?? 0 }
    var estaTerminada: Bool { progreso >= 100 }
    var estadoTexto: String { estaTerminada ? "Entregado" : "En proceso" }
    var colorEstado: UIColor { estaTerminada ? .systemGreen : .systemOrange }
    var nombreVehiculo: String { vehiculo?.nombreCompleto ?? "Vehículo sin asignar" }
    var placaVehiculo: String { vehiculo?.placa ?? "—" }

    /// Ícono y color de cada punto de la línea de tiempo (completada, actual o pendiente)
    func iconoEtapa(_ indice: Int) -> (nombre: String, color: UIColor) {
        if estaTerminada || indice < indiceEtapa {
            return ("checkmark.circle.fill", .systemGreen)
        }
        if indice == indiceEtapa {
            return ("circle.inset.filled", .systemOrange)
        }
        return ("circle", .systemGray3)
    }

    /// Texto de cada fila de la línea de tiempo
    func textoEtapa(_ indice: Int) -> String {
        if estaTerminada || indice < indiceEtapa { return "Completada" }
        if indice == indiceEtapa { return "En curso" }
        return "Pendiente"
    }

    /// Órdenes terminadas (Historial) o en curso (Inicio y Servicios), la más reciente primero.
    /// Vive aquí porque 3 pantallas leen órdenes y ninguna las modifica.
    static func buscar(en contexto: NSManagedObjectContext, terminadas: Bool) -> [OrdenServicioEntity] {
        let request: NSFetchRequest<OrdenServicioEntity> = OrdenServicioEntity.fetchRequest()
        if terminadas {
            request.predicate = NSPredicate(format: "progreso >= 100")
        } else {
            request.predicate = NSPredicate(format: "progreso < 100")
        }
        request.sortDescriptors = [NSSortDescriptor(key: "ultimaActualizacion", ascending: false)]
        return (try? contexto.fetch(request)) ?? []
    }

    static func actual(en contexto: NSManagedObjectContext) -> OrdenServicioEntity? {
        return buscar(en: contexto, terminadas: false).first
    }
}

// MARK: - Cita
extension CitaEntity {
    var colorEstado: UIColor {
        switch estado {
        case "Pendiente": return .systemOrange
        case "Confirmada": return .systemGreen
        case "Cancelada": return .systemRed
        default: return .systemGray
        }
    }

    var iconoEstado: String {
        switch estado {
        case "Pendiente": return "clock.fill"
        case "Confirmada": return "checkmark.circle.fill"
        case "Cancelada": return "xmark.circle.fill"
        default: return "calendar"
        }
    }
}

// MARK: - Reclamo
extension ReclamoEntity {
    var colorEstado: UIColor {
        switch estado {
        case "Pendiente": return .systemOrange
        case "En revisión": return .systemBlue
        case "Resuelto": return .systemGreen
        default: return .systemGray
        }
    }

    var iconoEstado: String {
        switch estado {
        case "Pendiente": return "clock.fill"
        case "En revisión": return "magnifyingglass.circle.fill"
        case "Resuelto": return "checkmark.circle.fill"
        default: return "exclamationmark.circle.fill"
        }
    }
}

// MARK: - Notificación
extension NotificacionEntity {
    var icono: String { leida ? "bell" : "bell.badge.fill" }
    var colorIcono: UIColor { leida ? .systemGray : .systemBlue }
}

// MARK: - Datos de ejemplo (solo si la base está vacía)
enum DatosEjemplo {

    static func cargarSiVacio(en contexto: NSManagedObjectContext) {
        let request: NSFetchRequest<VehiculoEntity> = VehiculoEntity.fetchRequest()
        guard let total = try? contexto.count(for: request), total == 0 else { return }

        let hilux = crearVehiculo(contexto, "Toyota", "Hilux", "ABC-123")
        let accent = crearVehiculo(contexto, "Hyundai", "Accent", "XYZ-789")

        crearOrden(contexto, hilux, "Reparación", 60, "Cambio de embrague y revisión de suspensión", dias: 0)
        crearOrden(contexto, hilux, "Entrega", 100, "Cambio de aceite y filtros", dias: -40)
        crearOrden(contexto, accent, "Entrega", 100, "Revisión de frenos", dias: -90)

        crearCita(contexto, "Mantenimiento preventivo", "Confirmada", dias: 3)
        crearCita(contexto, "Revisión de frenos", "Pendiente", dias: 10)
        crearCita(contexto, "Cambio de aceite", "Confirmada", dias: -20)

        let reclamo = ReclamoEntity(context: contexto)
        reclamo.id = UUID()
        reclamo.titulo = "Demora en la entrega"
        reclamo.descripcion = "El vehículo debía entregarse el lunes y sigue en reparación."
        reclamo.estado = "En revisión"
        reclamo.fecha = fecha(dias: -2)

        crearAviso(contexto, "Diagnóstico listo", "Ya terminamos el diagnóstico de tu Toyota Hilux.", leida: false, dias: -1)
        crearAviso(contexto, "Cita confirmada", "Tu cita de mantenimiento preventivo fue confirmada.", leida: false, dias: -2)
        crearAviso(contexto, "Servicio entregado", "Tu Hyundai Accent fue entregado. ¡Gracias!", leida: true, dias: -90)

        do {
            try contexto.save()
        } catch {
            print("Error al guardar datos de ejemplo: \(error.localizedDescription)")
        }
    }

    private static func fecha(dias: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: dias, to: Date()) ?? Date()
    }

    private static func crearVehiculo(_ contexto: NSManagedObjectContext, _ marca: String, _ modelo: String, _ placa: String) -> VehiculoEntity {
        let vehiculo = VehiculoEntity(context: contexto)
        vehiculo.id = UUID()
        vehiculo.marca = marca
        vehiculo.modelo = modelo
        vehiculo.placa = placa
        return vehiculo
    }

    private static func crearOrden(_ contexto: NSManagedObjectContext, _ vehiculo: VehiculoEntity, _ etapa: String, _ progreso: Int16, _ descripcion: String, dias: Int) {
        let orden = OrdenServicioEntity(context: contexto)
        orden.id = UUID()
        orden.vehiculo = vehiculo
        orden.etapa = etapa
        orden.progreso = progreso
        orden.descripcion = descripcion
        orden.ultimaActualizacion = fecha(dias: dias)
    }

    private static func crearCita(_ contexto: NSManagedObjectContext, _ motivo: String, _ estado: String, dias: Int) {
        let cita = CitaEntity(context: contexto)
        cita.id = UUID()
        cita.motivo = motivo
        cita.estado = estado
        cita.fecha = fecha(dias: dias)
    }

    private static func crearAviso(_ contexto: NSManagedObjectContext, _ titulo: String, _ mensaje: String, leida: Bool, dias: Int) {
        let aviso = NotificacionEntity(context: contexto)
        aviso.id = UUID()
        aviso.titulo = titulo
        aviso.mensaje = mensaje
        aviso.leida = leida
        aviso.fecha = fecha(dias: dias)
    }
}

