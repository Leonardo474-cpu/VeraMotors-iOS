//  CalificacionEntity+CoreDataProperties.swift
//  ProyectoTalleAutomotriz

public import Foundation
public import CoreData


public typealias CalificacionEntityCoreDataPropertiesSet = NSSet

extension CalificacionEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CalificacionEntity> {
        return NSFetchRequest<CalificacionEntity>(entityName: "CalificacionEntity")
    }

    @NSManaged nonisolated public var comentario: String
    @NSManaged nonisolated public var estrellas: Int16
    @NSManaged nonisolated public var fecha: Date
    @NSManaged nonisolated public var id: UUID

}

extension CalificacionEntity : Identifiable {

}
