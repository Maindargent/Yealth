//
//  APIServices.swift
//  Yealth
//
//  Created by Apprenant 87 on 28/11/2026.
//

import Foundation

private struct OFFV3SearchResponse: Decodable {
    let hits: [OFFV3Product]
}

private struct OFFV3Product: Decodable {
    let productName: String?
    let productNameFr: String?
    let nutriments: OFFNutriments?
    
    enum CodingKeys: String, CodingKey {
        case productName = "product_name"
        case productNameFr = "product_name_fr"
        case nutriments
    }
}

private struct OFFNutriments: Decodable {
    let energyKcal100g: Double?
    let proteins100g: Double?
    let carbohydrates100g: Double?
    let fat100g: Double?
    
    enum CodingKeys: String, CodingKey {
        case energyKcal100g = "energy-kcal_100g"
        case proteins100g = "proteins_100g"
        case carbohydrates100g = "carbohydrates_100g"
        case fat100g = "fat_100g"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        energyKcal100g = Self.decodeDouble(container, .energyKcal100g)
        proteins100g = Self.decodeDouble(container, .proteins100g)
        carbohydrates100g = Self.decodeDouble(container, .carbohydrates100g)
        fat100g = Self.decodeDouble(container, .fat100g)
    }
    
    private static func decodeDouble(_ c: KeyedDecodingContainer<CodingKeys>, _ k: CodingKeys) -> Double? {
        if let v = try? c.decode(Double.self, forKey: k) { return v }
        if let s = try? c.decode(String.self, forKey: k) { return Double(s) }
        return nil
    }
}

enum APIError: Error, LocalizedError {
    case invalidURL
    case serverError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "URL de recherche invalide."
        case .serverError: return "Erreur lors de la communication avec le serveur."
        }
    }
}

@MainActor
class APIService {
    static let shared = APIService()
    private init() {}
    private let vaporBaseURL = "http://127.0.0.1:8080"
    
    func searchFoodsOpenFoodFacts(query: String, vegetarianOnly: Bool = false) async throws -> [FoodItem] {
        var components = URLComponents(string: "https://search.openfoodfacts.org/search")
        var fullQuery = query
        if vegetarianOnly {
            fullQuery += " ingredients_analysis_tags:en:vegetarian"
        }
        
        components?.queryItems = [
            URLQueryItem(name: "q", value: fullQuery),
            URLQueryItem(name: "page_size", value: "15"),
            URLQueryItem(name: "fields", value: "product_name,product_name_fr,nutriments")
        ]
        
        guard let url = components?.url else { throw APIError.invalidURL }
        print("🌐 Requête envoyée : \(url.absoluteString)")
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        request.setValue("Yealth-iOS/1.0 (contact@yealth.app)", forHTTPHeaderField: "User-Agent")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.serverError
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError
        }
        
        let decoded = try JSONDecoder().decode(OFFV3SearchResponse.self, from: data)
        
        return decoded.hits.compactMap { product in
            let name = (product.productNameFr?.isEmpty == false ? product.productNameFr : product.productName) ?? ""
            guard !name.isEmpty,
                  let nutriments = product.nutriments,
                  let calories = nutriments.energyKcal100g else {
                return nil
            }
            
            return FoodItem(
                id: UUID(),
                foodName: name,
                caloriesPer100g: calories,
                proteinsPer100g: nutriments.proteins100g ?? 0,
                carbsPer100g: nutriments.carbohydrates100g ?? 0,
                fatsPer100g: nutriments.fat100g ?? 0
            )
        }
    }
    
    func saveMealEntryToVapor(food: FoodItem, quantity: Double, token: String) async throws {
        guard let url = URL(string: "\(vaporBaseURL)/meals") else { throw APIError.invalidURL }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let payload: [String: Any] = [
            "food_name": food.foodName,
            "calories_per_100g": food.caloriesPer100g,
            "proteins_per_100g": food.proteinsPer100g,
            "carbs_per_100g": food.carbsPer100g,
            "fats_per_100g": food.fatsPer100g,
            "quantity": quantity
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        
        let (_, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError
        }
    }
}
