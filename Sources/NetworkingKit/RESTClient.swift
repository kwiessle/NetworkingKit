//
//  RESTClient.swift
//  NetworkingKit
//
//  Created by kiefer on 23/01/2026.
//

import Foundation

public struct Authenticator: Sendable {
    let authenticate: @Sendable () async throws -> HTTPAuthorization
    public init(authenticate: @Sendable @escaping () async throws -> HTTPAuthorization) {
        self.authenticate = authenticate
    }
}

public struct ErrorInterceptor: Sendable {
    let intercept: @Sendable (RESTClient.Response) throws -> Error
    public init(intercept: @Sendable @escaping (RESTClient.Response) throws -> Error) {
        self.intercept = intercept
    }
}


public final class RESTClient: Sendable {

    
    public struct Response {
        let request: URLRequest
        let status: HTTPStatus
        let data: Data
    }
    
    
    private let session: URLSession
    private let baseUrl: URL
    private let jsonDecoder: JSONDecoder
    private let jsonEncoder: JSONEncoder
    private let defaultHeaders: [String: String]
    private let defaultTimeout: TimeInterval
    private let cachePolicy: URLRequest.CachePolicy
    private let authenticator: Authenticator?
    private let errorInterceptor: ErrorInterceptor?

    
    public init(
        session: URLSession = .shared,
        baseUrl: URL,
        timeout: TimeInterval = 10,
        carchPolicy: URLRequest.CachePolicy = .useProtocolCachePolicy,
        jsonDecoder: JSONDecoder = .init(),
        jsonEncoder: JSONEncoder = .init(),
        defaultHeaders: [String: String] = [:],
        authenticator: Authenticator? = nil,
        errorInterceptor: ErrorInterceptor? = nil
    ) {
        self.session = session
        self.baseUrl = baseUrl
        self.defaultTimeout = timeout
        self.cachePolicy = carchPolicy
        self.jsonDecoder = jsonDecoder
        self.jsonEncoder = jsonEncoder
        self.defaultHeaders = defaultHeaders
        self.authenticator = authenticator
        self.errorInterceptor = errorInterceptor
    }
    

    
    
    func interceptApiError(_ response: Response) throws -> Error {
        let domain = response.request.url?.absoluteString ?? self.baseUrl.absoluteString
        return NSError(domain: domain, code: response.status.rawValue, userInfo: [
            NSLocalizedDescriptionKey: response.status.description,
            "data": response.data
        ])
    }
    

    public final func makeRequest(_ method: HTTPMethod, path: String, queryItems: [String: LosslessStringConvertible], body: (any Encodable)?, authenticated: Bool) async throws -> URLRequest {
        var urlComponents = URLComponents(url: self.baseUrl, resolvingAgainstBaseURL: false)
        urlComponents?.path = path.description
        if !queryItems.isEmpty {
            urlComponents?.queryItems = queryItems.map { URLQueryItem(name: $0.key, value: $0.value.description) }
        }
        guard let url = urlComponents?.url else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url, cachePolicy: self.cachePolicy, timeoutInterval: self.defaultTimeout)
        request.httpMethod = method.rawValue
        request.allHTTPHeaderFields = self.defaultHeaders
        if authenticated, let authorization = try await self.authenticator?.authenticate() {
            request.setValue(authorization.headerValue, forHTTPHeaderField: "Authorization")
        }
        if let body = body {
            request.httpBody = try self.jsonEncoder.encode(body)
        }
        return request
    }
    
    @discardableResult
    public final func performTask(request: URLRequest) async throws -> Response {
        let (data, response) = try await self.session.data(for: request)
        guard let statusCode = (response as? HTTPURLResponse)?.statusCode, let status = HTTPStatus(rawValue: statusCode) else {
            throw URLError(.badServerResponse)
        }
        Logger.log(request: request, status: status, data: data)
        if status.isSuccess || status.isClientError || status.isServerError {
            return Response(request: request, status: status, data: data)
        } else {
            throw URLError(.unknown)
        }
    }
    
    
    public final func decode<T>(_ response: Response) throws -> T where T: Decodable {
        if response.status.isSuccess {
            return try self.jsonDecoder.decode(T.self, from: response.data)
        } else if response.status.isClientError || response.status.isServerError {
            throw try self.interceptApiError(response)
        } else {
            throw URLError(.unknown)
        }
    }
    
    
    
    // MARK: - Methods
    
    // GET
    
    public final func get<D>(path: String, queryItems: [String: LosslessStringConvertible] = [:], authenticated: Bool) async throws -> D where D: Decodable {
        let request = try await self.makeRequest(.GET, path: path, queryItems: queryItems, body: nil, authenticated: authenticated)
        let response = try await self.performTask(request: request)
        return try self.decode(response)
    }
    
    public final func put(path: String, body: any Encodable, authenticated: Bool) async throws {
        let request = try await self.makeRequest(.PUT, path: path, queryItems: [:], body: body, authenticated: authenticated)
        try await self.performTask(request: request)
    }
    
    // PUT
    
    public final func put<D>(path: String, body: any Encodable, authenticated: Bool) async throws -> D where D: Decodable {
        let request = try await self.makeRequest(.PUT, path: path, queryItems: [:], body: body, authenticated: authenticated)
        let response = try await self.performTask(request: request)
        return try self.decode(response)
    }
    
    // POST
    
    public final func post(path: String, body: any Encodable, authenticated: Bool) async throws {
        let request = try await self.makeRequest(.POST, path: path, queryItems: [:], body: body, authenticated: authenticated)
        try await self.performTask(request: request)
    }
    
    public final func post<D>(path: String, body: any Encodable, authenticated: Bool) async throws -> D where D: Decodable {
        let request = try await self.makeRequest(.POST, path: path, queryItems: [:], body: body, authenticated: authenticated)
        let response = try await self.performTask(request: request)
        return try self.decode(response)
    }
    
    // DELETE
    
    public final func delete(path: String, authenticated: Bool) async throws {
        let request = try await self.makeRequest(.DELETE, path: path, queryItems: [:], body: nil, authenticated: authenticated)
        try await self.performTask(request: request)
    }
    
    public final func delete<D>(path: String, authenticated: Bool) async throws -> D where D: Decodable {
        let request = try await self.makeRequest(.DELETE, path: path, queryItems: [:], body: nil, authenticated: authenticated)
        let response = try await self.performTask(request: request)
        return try self.decode(response)
    }
    
    
    
}
