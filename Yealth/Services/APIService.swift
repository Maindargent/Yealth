//
//  APIServices.swift
//  Yealth
//
//  Created by Apprenant 87 on 28/11/2026.
//

import Foundation

// Structures de décodage pour l'API Open Food Facts
private struct OFFSearchResponse: Decodable {
    let products: [OFFProduct]
}

private struct OFFProduct: Decodable {
    let code: String?
    let productName: String?
    let productNameFr: String?
    let nutriments: OFFNutriments?
    let ingredientsAnalysisTags: [String]?
    
    enum CodingKeys: String, CodingKey {
        case code
        case productName = "product_name"
        case productNameFr = "product_name_fr"
        case nutriments
        case ingredientsAnalysisTags = "ingredients_analysis_tags"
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
        var components = URLComponents(string: "https://world.openfoodfacts.org/cgi/search.pl")
        var queryItems = [
            URLQueryItem(name: "search_terms", value: query),
            URLQueryItem(name: "search_simple", value: "1"),
            URLQueryItem(name: "action", value: "process"),
            URLQueryItem(name: "json", value: "1"),
            URLQueryItem(name: "page_size", value: "15"),
            URLQueryItem(name: "fields", value: "code,product_name,product_name_fr,nutriments,ingredients_analysis_tags")
        ]
        
        if vegetarianOnly {
            queryItems.append(URLQueryItem(name: "tagtype_0", value: "ingredients_analysis"))
            queryItems.append(URLQueryItem(name: "tag_contains_0", value: "contains"))
            queryItems.append(URLQueryItem(name: "tag_0", value: "en:vegetarian"))
        }
        
        components?.queryItems = queryItems
        
        guard let url = components?.url else { throw APIError.invalidURL }
        
        var request = URLRequest(url: url)
        request.setValue("ZakFit-iOS-StudentProject/1.0", forHTTPHeaderField: "User-Agent")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError
        }
        
        let decoded = try JSONDecoder().decode(OFFSearchResponse.self, from: data)
        
        return decoded.products.compactMap { product in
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
