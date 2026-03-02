//
//  PhotoDetailViewModel.swift
//  PhotoGallery
//
//  Created by Anmol Bandooni on 27/02/26.
//

import Foundation

class PhotoDetailViewModel {
    private let photo: PhotoEntity
    private let listViewModel: PhotoListViewModel
    
    var title: String {
        return photo.title ?? ""
    }
    
    var imageUrl: String {
        return photo.url ?? ""
    }
    
    var photoId: Int64 {
        return photo.id
    }
    
    init(photo: PhotoEntity, listViewModel: PhotoListViewModel) {
        self.photo = photo
        self.listViewModel = listViewModel
    }
    
    func updateTitle(_ newTitle: String) {
        listViewModel.updatePhotoTitle(id: photo.id, newTitle: newTitle)
    }
    
    func deletePhoto() {
        listViewModel.deletePhoto(id: photo.id)
    }
}
