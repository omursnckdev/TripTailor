//
//  Photo.swift
//  TripTailor
//
//  Created by Claude on 2025-11-10.
//

import Foundation
import FirebaseFirestoreSwift

struct Photo: Codable, Identifiable {
    @DocumentID var id: String?
    var tripId: String
    var uploadedBy: String // User ID
    var url: String // Firebase Storage URL
    var thumbnailURL: String?
    var caption: String?
    var location: PhotoLocation?
    var dayNumber: Int? // Associated day in itinerary
    var placeId: String? // Associated place
    var createdAt: Date
    var likes: [String] // Array of user IDs who liked
    var tags: [String]

    enum CodingKeys: String, CodingKey {
        case id
        case tripId
        case uploadedBy
        case url
        case thumbnailURL
        case caption
        case location
        case dayNumber
        case placeId
        case createdAt
        case likes
        case tags
    }
}

struct PhotoLocation: Codable {
    var latitude: Double
    var longitude: Double
    var name: String?
}

struct PhotoAlbum: Codable, Identifiable {
    @DocumentID var id: String?
    var tripId: String
    var name: String
    var description: String?
    var coverPhotoURL: String?
    var photoIds: [String]
    var createdBy: String
    var createdAt: Date
    var isShared: Bool
    var sharedWith: [String] // User IDs

    enum CodingKeys: String, CodingKey {
        case id
        case tripId
        case name
        case description
        case coverPhotoURL
        case photoIds
        case createdBy
        case createdAt
        case isShared
        case sharedWith
    }
}
