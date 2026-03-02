//
//  Constants.swift
//  PhotoGallery
//
//  Created by Anmol Bandooni on 27/02/26.
//

import Foundation

struct Constants {
    
    // MARK: - API
    struct API {
        static let baseURL = "https://jsonplaceholder.typicode.com/photos"
    }
    
    // MARK: - CoreData
    struct CoreData {
        static let modelName = "PhotoGallery"
        static let entityName = "PhotoEntity"
        
        // Error Messages
        static let loadStoreFailed = "Failed to load Core Data stack:"
        static let saveContextFailed = "Failed to save context:"
        static let fetchPhotosFailed = "Failed to fetch photos:"
        static let savePhotosFailed = "Failed to save photos:"
        static let updatePhotoFailed = "Failed to update photo:"
        static let deletePhotoFailed = "Failed to delete photo:"
    }
    
    // MARK: - UI Configuration
    struct UI {
        static let batchSize = 30
        static let imageCacheLimit = 100
    }
    
    // MARK: - Strings
    struct Strings {
        static let noPhotosAvailable = "No Photos Available"
        static let error = "Error"
        static let ok = "OK"
        static let retry = "Retry"
        
        static let deletePhotoTitle = "Delete Photo"
        static let deletePhotoMessage = "Are you sure you want to delete this photo?"
        static let cancel = "Cancel"
        static let delete = "Delete"
        
        static let trashIcon = "trash"
        static let photoIcon = "photo"
        
        static let enterTitle = "Enter title"
        static let saveChanges = "Save Changes"
        static let photoDetails = "Photo Details"
        static let photoGallery = "Photo Gallery"
        
        static let invalidTitle = "Invalid Title"
        static let invalidTitleMessage = "Please enter a valid title"
        
        static let success = "Success"
        static let titleUpdatedSuccessfully = "Title updated successfully"
        
        
        // API Errors
        static let invalidURL = "Invalid URL"
        static let noDataReceived = "No data received"
        static let decodingFailed = "Failed to decode response"
        static let networkErrorPrefix = "Network error:"
        
    }
}
