import Foundation

protocol NetworkServiceProtocol {
    func fetch<T: Decodable>(url: URL) async throws -> T
}

class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func fetch<T: Decodable>(url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
                throw NetworkError.authenticationError("Invalid API key. Please check your WeatherAPI.com API key in Constants.swift")
            } else if httpResponse.statusCode == 400 {
                throw NetworkError.badRequest("Invalid request: \(errorMessage)")
            } else {
                throw NetworkError.httpError(httpResponse.statusCode, errorMessage)
            }
        }
        
        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingError(error)
        }
    }
}

enum NetworkError: Error, LocalizedError {
    case invalidResponse
    case decodingError(Error)
    case invalidURL
    case authenticationError(String)
    case badRequest(String)
    case httpError(Int, String)
    
    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from server"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .invalidURL:
            return "Invalid URL"
        case .authenticationError(let message):
            return message
        case .badRequest(let message):
            return message
        case .httpError(let code, let message):
            return "HTTP Error \(code): \(message)"
        }
    }
}


