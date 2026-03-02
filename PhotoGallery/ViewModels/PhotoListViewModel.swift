//
//  PhotoListViewModel.swift
//  PhotoGallery
//
//  Created by Anmol Bandooni on 27/02/26.
//

import Foundation
import UIKit

protocol PhotoListViewModelDelegate: AnyObject {
    func didUpdatePhotos()
    func didEncounterError(message: String)
    func didStartLoading()
    func didFinishLoading()
}

class PhotoListViewModel {
    weak var delegate: PhotoListViewModelDelegate?
    
    private let apiService = APIService()
    private let coreDataService = CoreDataService.shared
    
    private var allPhotos: [PhotoEntity] = []
    private var displayedPhotos: [PhotoEntity] = []
    
    private var currentBatch = 0
    private let batchSize = 30
    
    var photosCount: Int {
        return displayedPhotos.count
    }
    
    func photo(at index: Int) -> PhotoEntity? {
        guard index < displayedPhotos.count else { return nil }
        return displayedPhotos[index]
    }
    
    // MARK: - Load Data
    func loadPhotos() {
        // Load from Core Data first
        let savedPhotos = coreDataService.fetchPhotos()
        
        if !savedPhotos.isEmpty {
            self.allPhotos = savedPhotos
            loadNextBatch()
            delegate?.didUpdatePhotos()
        } else {
            // Fetch from API if Core Data is empty
            fetchFromAPI()
        }
    }
    
    private func fetchFromAPI() {
        delegate?.didStartLoading()
        
        apiService.fetchPhotos { [weak self] result in
            DispatchQueue.main.async {
                self?.delegate?.didFinishLoading()
                
                switch result {
                case .success(let photos):
                    self?.coreDataService.savePhotos(photos)
                    self?.allPhotos = self?.coreDataService.fetchPhotos() ?? []
                    self?.loadNextBatch()
                    self?.delegate?.didUpdatePhotos()
                    
                case .failure(let error):
                    self?.delegate?.didEncounterError(message: error.message)
                }
            }
        }
    }
    
    // MARK: - Pagination
    func loadNextBatch() {
        let startIndex = currentBatch * batchSize
        guard startIndex < allPhotos.count else { return }
        
        let endIndex = min(startIndex + batchSize, allPhotos.count)
        let newPhotos = Array(allPhotos[startIndex..<endIndex])
        
        displayedPhotos.append(contentsOf: newPhotos)
        currentBatch += 1
    }
    
    func shouldLoadMorePhotos(currentIndex: Int) -> Bool {
        return currentIndex >= displayedPhotos.count - 5
    }
    
    // MARK: - Update Photo
    func updatePhotoTitle(id: Int64, newTitle: String) {
        coreDataService.updatePhoto(id: id, newTitle: newTitle)
        
        // Update in memory
        if let index = allPhotos.firstIndex(where: { $0.id == id }) {
            allPhotos[index].title = newTitle
        }
        
        if let index = displayedPhotos.firstIndex(where: { $0.id == id }) {
            displayedPhotos[index].title = newTitle
            delegate?.didUpdatePhotos()
        }
    }
    
    private func refreshCurrentBatch() {
        let startIndex = currentBatch * batchSize
        let endIndex = min(startIndex + batchSize, allPhotos.count)
        
        if startIndex < allPhotos.count {
            displayedPhotos = Array(allPhotos[startIndex..<endIndex])
        } else {
          
            if currentBatch > 0 {
                currentBatch -= 1
                refreshCurrentBatch()
            } else {
                displayedPhotos = []
            }
        }
    }
    
    // MARK: - Delete Photo
    func deletePhoto(id: Int64) {
        print("🗑️ Deleting photo with id: \(id)")
        coreDataService.deletePhoto(id: id)
        
      
        allPhotos = coreDataService.fetchPhotos()  // Refresh from Core Data
        
        refreshCurrentBatch()
        
        print("📦 allPhotos count: \(allPhotos.count), displayedPhotos count: \(displayedPhotos.count)")
        delegate?.didUpdatePhotos()
    }

}
