//  OrdenServicioEntity+CoreDataProperties.swift
//  ProyectoTalleAutomotriz


public import Foundation
public import CoreData


public typealias OrdenServicioEntityCoreDataPropertiesSet = NSSet

extension OrdenServicioEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<OrdenServicioEntity> {
        return NSFetchRequest<OrdenServicioEntity>(entityName: "OrdenServicioEntity")
    }

    @NSManaged nonisolated public var id: UUID
    @NSManaged nonisolated public var descripcion: String
    @NSManaged nonisolated public var etapa: String
    @NSManaged nonisolated public var progreso: Int16
    @NSManaged nonisolated public var ultimaActualizacion: Date
    @NSManaged nonisolated public var vehiculo: VehiculoEntity?

}

extension OrdenServicioEntity : Identifiable {

}
