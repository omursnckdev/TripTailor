import Foundation

class GeminiService {
    static let shared = GeminiService()
    private let apiKey = ProcessInfo.processInfo.environment["GEMINI_API_KEY"] ?? ""
    private let baseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"

    private init() {}

    func generateItinerary(
        cities: [City],
        startDate: Date,
        endDate: Date,
        interests: [String],
        budget: Double?,
        numberOfPeople: Int
    ) async throws -> ItineraryResponse {
        let days = Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0 + 1

        let prompt = buildPrompt(
            cities: cities,
            days: days,
            startDate: startDate,
            interests: interests,
            budget: budget,
            numberOfPeople: numberOfPeople
        )

        let response = try await makeRequest(prompt: prompt)
        return try parseItineraryResponse(response, startDate: startDate, cities: cities)
    }

    func getSuggestions(for place: String, category: String, context: String) async throws -> [String] {
        let prompt = """
        Suggest 5 similar \(category) places near \(place).
        Context: \(context)
        Return only a JSON array of place names.
        """

        let response = try await makeRequest(prompt: prompt)
        return try parseSuggestionsResponse(response)
    }

    func optimizeRoute(places: [Place]) async throws -> [Place] {
        let placesDescription = places.enumerated().map { index, place in
            "\(index + 1). \(place.name) at (\(place.latitude), \(place.longitude))"
        }.joined(separator: "\n")

        let prompt = """
        Optimize the following route for efficient travel:
        \(placesDescription)

        Return the optimized order as a JSON array of indices (1-based).
        Consider:
        - Geographical proximity
        - Typical opening hours
        - Logical flow (e.g., breakfast before lunch)
        """

        let response = try await makeRequest(prompt: prompt)
        let order = try parseRouteOptimization(response)

        return order.compactMap { index in
            guard index > 0 && index <= places.count else { return nil }
            return places[index - 1]
        }
    }

    // MARK: - Private Methods

    private func buildPrompt(
        cities: [City],
        days: Int,
        startDate: Date,
        interests: [String],
        budget: Double?,
        numberOfPeople: Int
    ) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium

        var prompt = """
        Create a detailed \(days)-day travel itinerary starting from \(dateFormatter.string(from: startDate)).

        Destinations: \(cities.map { "\($0.name), \($0.country)" }.joined(separator: "; "))
        Travelers: \(numberOfPeople) person(s)
        Interests: \(interests.joined(separator: ", "))
        """

        if let budget = budget {
            prompt += "\nDaily Budget: $\(budget / Double(days)) per person"
        }

        prompt += """

        Requirements:
        - Create a day-by-day itinerary with specific places
        - Include breakfast, lunch, and dinner recommendations
        - Suggest 3-5 attractions or activities per day
        - Include photo-worthy spots
        - Provide estimated costs where applicable
        - Consider travel time between locations
        - Balance popular attractions with hidden gems

        Return the response in the following JSON format:
        {
          "days": [
            {
              "dayNumber": 1,
              "date": "YYYY-MM-DD",
              "city": "City Name",
              "places": [
                {
                  "name": "Place Name",
                  "category": "restaurant|cafe|museum|attraction|park|shopping|nightlife|photoSpot",
                  "description": "Brief description",
                  "estimatedCost": 0.0,
                  "recommendedTime": "HH:MM",
                  "duration": 60,
                  "address": "Full address",
                  "tips": "Local tips or insights"
                }
              ]
            }
          ],
          "overview": "Brief trip overview",
          "budgetBreakdown": {
            "food": 0.0,
            "activities": 0.0,
            "transportation": 0.0
          }
        }
        """

        return prompt
    }

    private func makeRequest(prompt: String) async throws -> String {
        guard let url = URL(string: "\(baseURL)?key=\(apiKey)") else {
            throw GeminiError.invalidURL
        }

        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt]
                    ]
                ]
            ],
            "generationConfig": [
                "temperature": 0.7,
                "topK": 40,
                "topP": 0.95,
                "maxOutputTokens": 8192
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw GeminiError.invalidResponse
        }

        let jsonResponse = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let candidates = jsonResponse?["candidates"] as? [[String: Any]],
              let firstCandidate = candidates.first,
              let content = firstCandidate["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]],
              let text = parts.first?["text"] as? String else {
            throw GeminiError.invalidResponse
        }

        return text
    }

    private func parseItineraryResponse(_ response: String, startDate: Date, cities: [City]) throws -> ItineraryResponse {
        // Extract JSON from response (Gemini might wrap it in markdown code blocks)
        let jsonString = response
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = jsonString.data(using: .utf8) else {
            throw GeminiError.invalidResponse
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(ItineraryResponse.self, from: data)
    }

    private func parseSuggestionsResponse(_ response: String) throws -> [String] {
        let jsonString = response
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = jsonString.data(using: .utf8) else {
            throw GeminiError.invalidResponse
        }

        return try JSONDecoder().decode([String].self, from: data)
    }

    private func parseRouteOptimization(_ response: String) throws -> [Int] {
        let jsonString = response
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = jsonString.data(using: .utf8) else {
            throw GeminiError.invalidResponse
        }

        return try JSONDecoder().decode([Int].self, from: data)
    }
}

// MARK: - Models

struct ItineraryResponse: Codable {
    let days: [DayItinerary]
    let overview: String?
    let budgetBreakdown: BudgetBreakdown?
}

struct DayItinerary: Codable {
    let dayNumber: Int
    let date: String
    let city: String?
    let places: [PlaceItinerary]
}

struct PlaceItinerary: Codable {
    let name: String
    let category: String
    let description: String?
    let estimatedCost: Double?
    let recommendedTime: String?
    let duration: Int?
    let address: String?
    let tips: String?
}

struct BudgetBreakdown: Codable {
    let food: Double?
    let activities: Double?
    let transportation: Double?
}

enum GeminiError: LocalizedError {
    case invalidURL
    case invalidResponse
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse: return "Invalid response from AI service"
        case .apiError(let message): return "API Error: \(message)"
        }
    }
}
