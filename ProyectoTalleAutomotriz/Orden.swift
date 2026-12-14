import Foundation

struct Orden: Decodable {

    let id: String
    let codigo_ods: String
    let numero_ticket: String
    let vehiculo: Vehiculo
    let tipo_procedimiento: String?
    let motivo_ingreso: String
    let estado_actual: EstadoOrden
    let estado_aprobacion_cliente: String
    let fecha_ingreso: String
    let fecha_salida: String?
    let updated_at: String

    var nombreVehiculo: String {
        return vehiculo.nombreCompleto
    }

    var descripcion: String {
        return tipo_procedimiento ?? motivo_ingreso
    }

    var fechaActualizacion: Date {
        return FechaAPI.convertir(updated_at)
            ?? .distantPast
    }

    var fechaSalida: Date {
        guard let fecha_salida else {
            return .distantPast
        }

        return FechaAPI.convertir(fecha_salida)
            ?? .distantPast
    }

    var aprobacionTexto: String {

        switch estado_aprobacion_cliente {

        case "PENDIENTE":
            return "Pendiente"

        case "APROBADO":
            return "Aprobado"

        case "RECHAZADO":
            return "Rechazado"

        default:
            return estado_aprobacion_cliente
        }
    }

    var detalleTexto: String {

        let salida = fecha_salida.map {
            FechaAPI.mostrar($0)
        } ?? "Pendiente"

        return """
        Orden: \(codigo_ods)
        Ticket: \(numero_ticket)

        Vehículo: \(nombreVehiculo)
        Placa: \(vehiculo.placa)

        Servicio: \(descripcion)
        Motivo: \(motivo_ingreso)

        Estado: \(estado_actual.nombre)
        Aprobación: \(aprobacionTexto)

        Ingreso: \(FechaAPI.mostrar(fecha_ingreso))
        Salida: \(salida)

        Actualización: \(FechaAPI.mostrar(updated_at))
        """
    }
}
