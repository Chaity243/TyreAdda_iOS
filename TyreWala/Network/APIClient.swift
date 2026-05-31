import Foundation

// MARK: - Network Error

enum APIError: LocalizedError {
    case noInternet
    case unauthorized
    case notFound
    case serverError(Int)
    case decodingError(String)
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .noInternet:       return "No internet connection. Please check your network."
        case .unauthorized:     return "Session expired. Please log in again."
        case .notFound:         return "Resource not found."
        case .serverError(let c): return "Server error (\(c)). Please try again."
        case .decodingError(let m): return "Data error: \(m)"
        case .unknown(let m):   return m
        }
    }
}

// MARK: - APIClient

class APIClient {
    static let shared = APIClient()
    private init() {}

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        return URLSession(configuration: config)
    }()

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        return d
    }()

    private var accessToken: String? {
        UserDefaults.standard.string(forKey: "access_token")
    }

    func saveToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: "access_token")
    }

    func clearToken() {
        UserDefaults.standard.removeObject(forKey: "access_token")
        UserDefaults.standard.removeObject(forKey: "user_id")
    }

    var isLoggedIn: Bool { !(accessToken?.isEmpty ?? true) }

    // MARK: - Core request methods

    func get<T: Decodable>(_ path: String) async throws -> T {
        let req = try makeRequest(path: path, method: "GET", body: nil as String?)
        return try await perform(req)
    }

    func post<B: Encodable, T: Decodable>(_ path: String, body: B) async throws -> T {
        let req = try makeRequest(path: path, method: "POST", body: body)
        return try await perform(req)
    }

    func patch<B: Encodable, T: Decodable>(_ path: String, body: B) async throws -> T {
        let req = try makeRequest(path: path, method: "PATCH", body: body)
        return try await perform(req)
    }

    func delete(_ path: String) async throws {
        let req = try makeRequest(path: path, method: "DELETE", body: nil as String?)
        _ = try await performRaw(req)
    }

    // MARK: - Private helpers

    private func makeRequest<B: Encodable>(path: String, method: String, body: B?) throws -> URLRequest {
        guard let url = URL(string: "\(API_BASE_URL)/\(path)") else {
            throw APIError.unknown("Invalid URL: \(path)")
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        if let token = accessToken {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body = body {
            req.httpBody = try JSONEncoder().encode(body)
        }
        return req
    }

    private func perform<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await performRaw(request)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error.localizedDescription)
        }
    }

    @discardableResult
    private func performRaw(_ request: URLRequest) async throws -> (Data, URLResponse) {
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch let urlError as URLError {
            if urlError.code == .notConnectedToInternet || urlError.code == .networkConnectionLost {
                throw APIError.noInternet
            }
            throw APIError.unknown(urlError.localizedDescription)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.unknown("Invalid response")
        }

        switch http.statusCode {
        case 200...299:
            return (data, response)
        case 401:
            clearToken()
            throw APIError.unauthorized
        case 404:
            throw APIError.notFound
        case 500...599:
            throw APIError.serverError(http.statusCode)
        default:
            // Try to extract error message from body
            if let msg = try? JSONDecoder().decode([String: String].self, from: data)["detail"] {
                throw APIError.unknown(msg)
            }
            throw APIError.serverError(http.statusCode)
        }
    }
}
