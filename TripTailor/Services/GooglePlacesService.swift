import Foundation
import CoreLocation

class GooglePlacesService {
    static let shared = GooglePlacesService()
    private let apiKey = ProcessInfo.processInfo.environment["GOOGLE_PLACES_API_KEY"] ?? ""

    private init() {}

    // MARK: - Place Search

    func searchPlaces(
        query: String,
        location: CLLocationCoordinate2D,
        radius: Int = 5000,
        type: String? = nil
    ) async throws -> [PlaceResult] {
        var urlComponents = URLComponents(string: "https://maps.googleapis.com/maps/api/place/nearbysearch/json")
        urlComponents?.queryItems = [
            URLQueryItem(name: "location", value: "\(location.latitude),\(location.longitude)"),
            URLQueryItem(name: "radius", value: "\(radius)"),
            URLQueryItem(name: "keyword", value: query),
            URLQueryItem(name: "key", value: apiKey)
        ]

        if let type = type {
            urlComponents?.queryItems?.append(URLQueryItem(name: "type", value: type))
        }

        guard let url = urlComponents?.url else {
            throw PlacesError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(PlacesResponse.self, from: data)

        return response.results
    }

    func getPlaceDetails(placeId: String) async throws -> PlaceDetail {
        var urlComponents = URLComponents(string: "https://maps.googleapis.com/maps/api/place/details/json")
        urlComponents?.queryItems = [
            URLQueryItem(name: "place_id", value: placeId),
            URLQueryItem(name: "fields", value: "name,formatted_address,geometry,rating,photos,price_level,opening_hours,website,formatted_phone_number,reviews"),
            URLQueryItem(name: "key", value: apiKey)
        ]

        guard let url = urlComponents?.url else {
            throw PlacesError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(PlaceDetailResponse.self, from: data)

        return response.result
    }

    func autocomplete(input: String) async throws -> [AutocompleteResult] {
        var urlComponents = URLComponents(string: "https://maps.googleapis.com/maps/api/place/autocomplete/json")
        urlComponents?.queryItems = [
            URLQueryItem(name: "input", value: input),
            URLQueryItem(name: "types", value: "(cities)"),
            URLQueryItem(name: "key", value: apiKey)
        ]

        guard let url = urlComponents?.url else {
            throw PlacesError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(AutocompleteResponse.self, from: data)

        return response.predictions
    }

    func getPhotoURL(photoReference: String, maxWidth: Int = 400) -> URL? {
        var urlComponents = URLComponents(string: "https://maps.googleapis.com/maps/api/place/photo")
        urlComponents?.queryItems = [
            URLQueryItem(name: "maxwidth", value: "\(maxWidth)"),
            URLQueryItem(name: "photo_reference", value: photoReference),
            URLQueryItem(name: "key", value: apiKey)
        ]

        return urlComponents?.url
    }
}

// MARK: - Models

struct PlacesResponse: Codable {
    let results: [PlaceResult]
    let status: String
}

struct PlaceResult: Codable, Identifiable {
    var id: String { placeId }
    let placeId: String
    let name: String
    let vicinity: String?
    let geometry: PlaceGeometry
    let rating: Double?
    let photos: [PlacePhoto]?
    let priceLevel: Int?
    let types: [String]?

    enum CodingKeys: String, CodingKey {
        case placeId = "place_id"
        case name
        case vicinity
        case geometry
        case rating
        case photos
        case priceLevel = "price_level"
        case types
    }
}

struct PlaceGeometry: Codable {
    let location: PlaceLocation
}

struct PlaceLocation: Codable {
    let lat: Double
    let lng: Double
}

struct PlacePhoto: Codable {
    let photoReference: String
    let width: Int
    let height: Int

    enum CodingKeys: String, CodingKey {
        case photoReference = "photo_reference"
        case width
        case height
    }
}

struct PlaceDetailResponse: Codable {
    let result: PlaceDetail
    let status: String
}

struct PlaceDetail: Codable {
    let name: String
    let formattedAddress: String?
    let geometry: PlaceGeometry
    let rating: Double?
    let photos: [PlacePhoto]?
    let priceLevel: Int?
    let openingHours: OpeningHours?
    let website: String?
    let formattedPhoneNumber: String?
    let reviews: [Review]?

    enum CodingKeys: String, CodingKey {
        case name
        case formattedAddress = "formatted_address"
        case geometry
        case rating
        case photos
        case priceLevel = "price_level"
        case openingHours = "opening_hours"
        case website
        case formattedPhoneNumber = "formatted_phone_number"
        case reviews
    }
}

struct OpeningHours: Codable {
    let openNow: Bool?
    let weekdayText: [String]?

    enum CodingKeys: String, CodingKey {
        case openNow = "open_now"
        case weekdayText = "weekday_text"
    }
}

struct Review: Codable {
    let authorName: String
    let rating: Int
    let text: String
    let time: Int

    enum CodingKeys: String, CodingKey {
        case authorName = "author_name"
        case rating
        case text
        case time
    }
}

struct AutocompleteResponse: Codable {
    let predictions: [AutocompleteResult]
    let status: String
}

struct AutocompleteResult: Codable, Identifiable {
    var id: String { placeId }
    let placeId: String
    let description: String
    let structuredFormatting: StructuredFormatting

    enum CodingKeys: String, CodingKey {
        case placeId = "place_id"
        case description
        case structuredFormatting = "structured_formatting"
    }
}

struct StructuredFormatting: Codable {
    let mainText: String
    let secondaryText: String?

    enum CodingKeys: String, CodingKey {
        case mainText = "main_text"
        case secondaryText = "secondary_text"
    }
}

enum PlacesError: LocalizedError {
    case invalidURL
    case invalidResponse
    case noResults

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse: return "Invalid response from server"
        case .noResults: return "No results found"
        }
    }
}
