//
//  PhotoViewModel.swift
//  TripTailor
//
//  Created by Claude on 2025-11-10.
//

import Foundation
import SwiftUI
import FirebaseAuth

@MainActor
class PhotoViewModel: ObservableObject {
    @Published var photos: [Photo] = []
    @Published var albums: [PhotoAlbum] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let firebaseService = FirebaseService.shared

    func loadPhotos(for tripId: String) async {
        isLoading = true
        errorMessage = nil

        do {
            photos = try await firebaseService.getTripPhotos(tripId: tripId)
        } catch {
            errorMessage = "error_uploading_photo".localized
            print("Error loading photos: \(error)")
        }

        isLoading = false
    }

    func uploadPhoto(
        tripId: String,
        imageData: Data,
        caption: String?,
        dayNumber: Int?,
        placeId: String?
    ) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        isLoading = true
        errorMessage = nil

        do {
            // Generate unique filename
            let fileName = "\(UUID().uuidString).jpg"

            // Upload to Firebase Storage
            let photoURL = try await firebaseService.uploadPhoto(
                tripId: tripId,
                imageData: imageData,
                fileName: fileName
            )

            // Create photo metadata
            let photo = Photo(
                tripId: tripId,
                uploadedBy: userId,
                url: photoURL,
                thumbnailURL: nil,
                caption: caption,
                location: nil,
                dayNumber: dayNumber,
                placeId: placeId,
                createdAt: Date(),
                likes: [],
                tags: []
            )

            // Save metadata
            _ = try await firebaseService.savePhotoMetadata(photo)

            // Reload photos
            await loadPhotos(for: tripId)
        } catch {
            errorMessage = "error_uploading_photo".localized
            print("Error uploading photo: \(error)")
        }

        isLoading = false
    }

    func deletePhoto(_ photo: Photo) async {
        isLoading = true
        errorMessage = nil

        do {
            // Delete from storage
            try await firebaseService.deletePhoto(photoURL: photo.url)

            // Delete metadata
            if let photoId = photo.id {
                try await firebaseService.deletePhotoMetadata(photoId: photoId)
            }

            // Remove from local array
            photos.removeAll { $0.id == photo.id }
        } catch {
            errorMessage = "error_uploading_photo".localized
            print("Error deleting photo: \(error)")
        }

        isLoading = false
    }

    func likePhoto(_ photo: Photo) async {
        guard let userId = Auth.auth().currentUser?.uid,
              let photoId = photo.id else { return }

        var updatedPhoto = photo
        if updatedPhoto.likes.contains(userId) {
            updatedPhoto.likes.removeAll { $0 == userId }
        } else {
            updatedPhoto.likes.append(userId)
        }

        do {
            _ = try await firebaseService.savePhotoMetadata(updatedPhoto)
            if let index = photos.firstIndex(where: { $0.id == photoId }) {
                photos[index] = updatedPhoto
            }
        } catch {
            print("Error liking photo: \(error)")
        }
    }

    func getPhotosByDay(dayNumber: Int) -> [Photo] {
        return photos.filter { $0.dayNumber == dayNumber }
    }

    func getPhotosByPlace(placeId: String) -> [Photo] {
        return photos.filter { $0.placeId == placeId }
    }
}
