//  VehiculoEntity+CoreDataProperties.swift
//  ProyectoTalleAutomotriz


public import Foundation
public import CoreData


public typealias VehiculoEntityCoreDataPropertiesSet = NSSet

extension VehiculoEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<VehiculoEntity> {
        return NSFetchRequest<VehiculoEntity>(entityName: "VehiculoEntity")
    }

    @NSManaged nonisolated public var id: UUID
    @NSManaged nonisolated public var marca: String
    @NSManaged nonisolated public var modelo: String
    @NSManaged nonisolated public var placa: String
    @NSManaged nonisolated public var ordenes: NSSet?

}

// MARK: Generated accessors for ordenes
extension VehiculoEntity {

    @objc(addOrdenesObject:)
    @NSManaged nonisolated public func addToOrdenes(_ value: OrdenServicioEntity)

    @objc(removeOrdenesObject:)
    @NSManaged nonisolated public func removeFromOrdenes(_ value: OrdenServicioEntity)

    @objc(addOrdenes:)
    @NSManaged nonisolated public func addToOrdenes(_ values: NSSet)

    @objc(removeOrdenes:)
    @NSManaged nonisolated public func removeFromOrdenes(_ values: NSSet)

}

extension VehiculoEntity : Identifiable {

}
