//  CitaEntity+CoreDataProperties.swift
//  ProyectoTalleAutomotriz


public import Foundation
public import CoreData


public typealias CitaEntityCoreDataPropertiesSet = NSSet

extension CitaEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CitaEntity> {
        return NSFetchRequest<CitaEntity>(entityName: "CitaEntity")
    }

    @NSManaged nonisolated public var id: UUID
    @NSManaged nonisolated public var fecha: Date
    @NSManaged nonisolated public var motivo: String
    @NSManaged nonisolated public var estado: String

}

extension CitaEntity : Identifiable {

}
