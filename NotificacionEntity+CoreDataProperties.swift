//  NotificacionEntity+CoreDataProperties.swift
//  ProyectoTalleAutomotriz

public import Foundation
public import CoreData


public typealias NotificacionEntityCoreDataPropertiesSet = NSSet

extension NotificacionEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<NotificacionEntity> {
        return NSFetchRequest<NotificacionEntity>(entityName: "NotificacionEntity")
    }

    @NSManaged nonisolated public var id: UUID
    @NSManaged nonisolated public var titulo: String
    @NSManaged nonisolated public var mensaje: String
    @NSManaged nonisolated public var fecha: Date
    @NSManaged nonisolated public var leida: Bool

}

extension NotificacionEntity : Identifiable {

}
