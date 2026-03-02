//
//  Photo.swift
//  PhotoGallery
//
//  Created by Anmol Bandooni on 27/02/26.
//

import Foundation
import CoreData

// MARK: - API Response Model
struct Photo: Codable {
    let id: Int
    let albumId: Int
    let title: String
    let url: String
    let thumbnailUrl: String
}

// MARK: - Core Data Conversion
extension Photo {
    func toCoreDataEntity(context: NSManagedObjectContext) -> PhotoEntity {
        let entity = PhotoEntity(context: context)
        entity.id = Int64(id)
        entity.albumId = Int64(albumId)
        entity.title = title
        entity.url = url
        entity.thumbnailUrl = thumbnailUrl
        return entity
    }
}
