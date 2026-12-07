//
//  CoreDataStack.swift
//  Tracker
//
//  Created by Adilkhan on 07/11/26.
//

import CoreData

final class CoreDataStack {

    // MARK: - Properties

    let persistentContainer: NSPersistentContainer

    var context: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    // Модель загружаем один раз: если несколько контейнеров (например, в тестах) создадут
    // свои копии модели, Core Data не сможет однозначно сопоставить классы TrackerCD и др. с сущностями
    private static var models: [String: NSManagedObjectModel] = [:]

    // MARK: - Initialization

    /// - Parameter inMemory: хранить данные только в памяти, без файла на диске. Используется в тестах.
    init(modelName: String = "Tracker", inMemory: Bool = false) {
        persistentContainer = NSPersistentContainer(name: modelName, managedObjectModel: Self.model(named: modelName))
        if inMemory {
            persistentContainer.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        persistentContainer.loadPersistentStores { _, error in
            if let error = error as NSError? {
                assertionFailure("Не удалось загрузить хранилище Core Data: \(error), \(error.userInfo)")
            }
        }
        persistentContainer.viewContext.automaticallyMergesChangesFromParent = true
    }

    // MARK: - Public Methods

    func saveContext() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            context.rollback()
            assertionFailure("Не удалось сохранить контекст Core Data: \(error)")
        }
    }

    // MARK: - Private Methods

    private static func model(named name: String) -> NSManagedObjectModel {
        if let model = models[name] {
            return model
        }
        guard
            let url = Bundle(for: CoreDataStack.self).url(forResource: name, withExtension: "momd"),
            let model = NSManagedObjectModel(contentsOf: url)
        else {
            preconditionFailure("Не найдена модель Core Data \(name)")
        }
        models[name] = model
        return model
    }
}
