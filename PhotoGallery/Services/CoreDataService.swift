//
//  CoreDataService.swift
//  PhotoGallery
//
//  Created by Anmol Bandooni on 27/02/26.
//

import CoreData
import UIKit

class CoreDataService {
    static let shared = CoreDataService()
    private init() {}
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: Constants.CoreData.modelName)
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("\(Constants.CoreData.loadStoreFailed) \(error)")
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    // MARK: - Save Context
    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("\(Constants.CoreData.saveContextFailed) \(error)")
            }
        }
    }
    
    // MARK: - Fetch Photos
    func fetchPhotos() -> [PhotoEntity] {
        let request: NSFetchRequest<PhotoEntity> = PhotoEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "id", ascending: true)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("\(Constants.CoreData.fetchPhotosFailed) \(error)")
            return []
        }
    }
    
    // MARK: - Save Photos
    func savePhotos(_ photos: [Photo]) {
        // Delete existing photos
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = PhotoEntity.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try context.execute(deleteRequest)
            
            // Save new photos
            for photo in photos {
                _ = photo.toCoreDataEntity(context: context)
            }
            saveContext()
        } catch {
            print("\(Constants.CoreData.savePhotosFailed) \(error)")
        }
    }
    
    // MARK: - Update Photo
    func updatePhoto(id: Int64, newTitle: String) {
        let request: NSFetchRequest<PhotoEntity> = PhotoEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", id)
        
        do {
            let results = try context.fetch(request)
            if let photo = results.first {
                photo.title = newTitle
                saveContext()
            }
        } catch {
            print("\(Constants.CoreData.updatePhotoFailed) \(error)")
        }
    }
    
    // MARK: - Delete Photo
    func deletePhoto(id: Int64) {
        let request: NSFetchRequest<PhotoEntity> = PhotoEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", id)
        
        do {
            let results = try context.fetch(request)
            if let photo = results.first {
                context.delete(photo)
                saveContext()
            }
        } catch {
            print("\(Constants.CoreData.deletePhotoFailed) \(error)")
        }
    }
}
