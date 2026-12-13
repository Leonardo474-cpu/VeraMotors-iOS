//  ReclamoEntity+CoreDataProperties.swift
//  ProyectoTalleAutomotriz


public import Foundation
public import CoreData


public typealias ReclamoEntityCoreDataPropertiesSet = NSSet

extension ReclamoEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ReclamoEntity> {
        return NSFetchRequest<ReclamoEntity>(entityName: "ReclamoEntity")
    }

    @NSManaged nonisolated public var id: UUID
    @NSManaged nonisolated public var titulo: String
    @NSManaged nonisolated public var descripcion: String
    @NSManaged nonisolated public var estado: String
    @NSManaged nonisolated public var fecha: Date

}

extension ReclamoEntity : Identifiable {

}
