//
//  APIServices.swift
//  Yealth
//
//  Created by Apprenant 87 on 28/11/2026.
//

import Foundation

final class APIService: Sendable {
    static let shared = APIService()
    private init() {}
    
    func searchFoodsOpenFoodFacts(query: String, vegetarianOnly: Bool = false) async throws -> [FoodItem] {
            var components = URLComponents(string: "https://world.openfoodfacts.org/cgi/search.pl")!
            var queryItems = [
                URLQueryItem(name: "search_terms", value: query),
                URLQueryItem(name: "search_simple", value: "1"),
                URLQueryItem(name: "action", value: "process"),
                URLQueryItem(name: "json", value: "1"),
                URLQueryItem(name: "page_size", value: "20")
            ]
            if vegetarianOnly {
                queryItems.append(URLQueryItem(name: "tagtype_0", value: "labels"))
                queryItems.append(URLQueryItem(name: "tag_contains_0", value: "contains"))
                queryItems.append(URLQueryItem(name: "tag_0", value: "vegetarian"))
            }
            components.queryItems = queryItems
            
            guard let url = components.url else { throw URLError(.badURL) }
            
            var request = URLRequest(url: url)
            request.setValue("YealthApp/1.0 (contact@yealth.app)", forHTTPHeaderField: "User-Agent")
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw NSError(domain: "OpenFoodFacts", code: http.statusCode, userInfo: [
                    NSLocalizedDescriptionKey: "Serveur Open Food Facts indisponible (HTTP \(http.statusCode))."
                ])
            }
            
            struct FlexibleDouble: Codable {
                let value: Double
                init(from decoder: Decoder) throws {
                    let container = try decoder.singleValueContainer()
                    if let d = try? container.decode(Double.self) {
                        value = d
                    } else if let s = try? container.decode(String.self), let d = Double(s) {
                        value = d
                    } else {
                        value = 0
                    }
                }
            }
            
            struct OFFResponse: Codable {
                let products: [OFFProduct]?
            }
            struct OFFProduct: Codable {
                let product_name: String?
                let product_name_fr: String?
                let nutriments: OFFNutriments?
            }
            struct OFFNutriments: Codable {
                let energy_kcal_100g: FlexibleDouble?
                let proteins_100g: FlexibleDouble?
                let carbohydrates_100g: FlexibleDouble?
                let fat_100g: FlexibleDouble?
                
                enum CodingKeys: String, CodingKey {
                    case energy_kcal_100g = "energy-kcal_100g"
                    case proteins_100g = "proteins_100g"
                    case carbohydrates_100g = "carbohydrates_100g"
                    case fat_100g = "fat_100g"
                }
            }
            
            let decoded = try JSONDecoder().decode(OFFResponse.self, from: data)
            return (decoded.products ?? []).compactMap { product in
                let rawName = (product.product_name_fr?.isEmpty == false ? product.product_name_fr : product.product_name) ?? ""
                let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !name.isEmpty, let nutriments = product.nutriments else { return nil }
                
                return FoodItem(
                    foodName: name,
                    caloriesPer100g: nutriments.energy_kcal_100g?.value ?? 0,
                    proteinsPer100g: nutriments.proteins_100g?.value ?? 0,
                    carbsPer100g: nutriments.carbohydrates_100g?.value ?? 0,
                    fatsPer100g: nutriments.fat_100g?.value ?? 0
                )
            }
        }
}

struct VaporFoodResponse: Codable {
    let id: UUID
    let foodName: String
    let caloriesPer100g: Double
    let proteinsPer100g: Double
    let carbsPer100g: Double
    let fatsPer100g: Double
    let availableQuantity: Double
}

struct VaporCreateFoodRequest: Codable {
    let foodName: String
    let caloriesPer100g: Double
    let proteinsPer100g: Double
    let carbsPer100g: Double
    let fatsPer100g: Double
    let availableQuantity: Double
    let offBarcode: String?
}

struct VaporMealFoodEntryResponse: Codable {
    let id: UUID
    let quantity: Double
    let food: VaporFoodResponse
}

struct VaporMealResponse: Codable {
    let id: UUID
    let mealName: String
    let mealType: String
    let mealDate: Date?
    let entries: [VaporMealFoodEntryResponse]?
}

struct VaporCreateMealIngredient: Codable {
    let foodId: UUID
    let quantity: Double
}

struct VaporCreateMealRequest: Codable {
    let mealName: String
    let mealType: String
    let ingredients: [VaporCreateMealIngredient]
}

extension APIService {
    private var vaporBaseURL: String { "http://127.0.0.1:8080" }
    
    private func authHeader(email: String = "test@yealth.app", password: String = "password123") -> String {
        let credentials = "\(email):\(password)"
        let base64 = Data(credentials.utf8).base64EncodedString()
        return "Basic \(base64)"
    }
    
    private var isoDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
    
    func fetchAvailableFoods() async throws -> [FoodItem] {
        guard let url = URL(string: "\(vaporBaseURL)/foods") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(authHeader(), forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        let items = try isoDecoder.decode([VaporFoodResponse].self, from: data)
        return items.map {
            FoodItem(
                id: $0.id,
                foodName: $0.foodName,
                caloriesPer100g: $0.caloriesPer100g,
                proteinsPer100g: $0.proteinsPer100g,
                carbsPer100g: $0.carbsPer100g,
                fatsPer100g: $0.fatsPer100g,
                availableQuantity: $0.availableQuantity
            )
        }
    }
    
    func saveFoodToVapor(_ food: FoodItem, quantity: Double) async throws -> FoodItem {
        guard let url = URL(string: "\(vaporBaseURL)/foods") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(authHeader(), forHTTPHeaderField: "Authorization")
        
        let payload = VaporCreateFoodRequest(
            foodName: food.foodName,
            caloriesPer100g: food.caloriesPer100g,
            proteinsPer100g: food.proteinsPer100g,
            carbsPer100g: food.carbsPer100g,
            fatsPer100g: food.fatsPer100g,
            availableQuantity: quantity,
            offBarcode: nil
        )
        request.httpBody = try JSONEncoder().encode(payload)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        let saved = try isoDecoder.decode(VaporFoodResponse.self, from: data)
        return FoodItem(
            id: saved.id,
            foodName: saved.foodName,
            caloriesPer100g: saved.caloriesPer100g,
            proteinsPer100g: saved.proteinsPer100g,
            carbsPer100g: saved.carbsPer100g,
            fatsPer100g: saved.fatsPer100g,
            availableQuantity: saved.availableQuantity
        )
    }
    
    func fetchMeals() async throws -> [Meal] {
        guard let url = URL(string: "\(vaporBaseURL)/meals") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(authHeader(), forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        let vaporMeals = try isoDecoder.decode([VaporMealResponse].self, from: data)
        return vaporMeals.map { vMeal in
            let entries = (vMeal.entries ?? []).map { entry in
                let foodItem = FoodItem(
                    id: entry.food.id,
                    foodName: entry.food.foodName,
                    caloriesPer100g: entry.food.caloriesPer100g,
                    proteinsPer100g: entry.food.proteinsPer100g,
                    carbsPer100g: entry.food.carbsPer100g,
                    fatsPer100g: entry.food.fatsPer100g,
                    availableQuantity: entry.food.availableQuantity
                )
                return MealFoodEntry(id: entry.id, food: foodItem, quantity: entry.quantity)
            }
            return Meal(
                id: vMeal.id,
                mealName: vMeal.mealName,
                date: vMeal.mealDate ?? Date(),
                entries: entries
            )
        }
    }
    
    func createMealOnVapor(mealName: String, mealType: String = "Lunch", entries: [MealFoodEntry]) async throws {
        guard let url = URL(string: "\(vaporBaseURL)/meals") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(authHeader(), forHTTPHeaderField: "Authorization")
        
        let ingredients = entries.map {
            VaporCreateMealIngredient(foodId: $0.food.id, quantity: $0.quantity)
        }
        let payload = VaporCreateMealRequest(
            mealName: mealName,
            mealType: mealType,
            ingredients: ingredients
        )
        request.httpBody = try JSONEncoder().encode(payload)
        
        let (_, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
    }
}
