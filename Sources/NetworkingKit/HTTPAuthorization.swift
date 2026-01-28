//
//  HTTPAuthorization.swift
//  NetworkingKit
//
//  Created by kiefer on 23/01/2026.
//

import Foundation

public enum HTTPAuthorization {
    /// RFC 7617
    case basic(username: String, password: String)

    /// RFC 6750 (OAuth 2.0)
    case bearer(String)

    /// RFC 7616
    /// Requiert un challenge serveur (WWW-Authenticate)
    case digest(parameters: [String: String])

    /// RFC 4559 / SPNEGO (Kerberos)
    case negotiate(String)
    
    case token(String)
}


public extension HTTPAuthorization {
    
    var headerValue: String {
        switch self {
        case .basic(let u, let p):
            let credentials = "\(u):\(p)"
            let data = credentials.data(using: .utf8) ?? Data()
            return "Basic \(data.base64EncodedString())"

        case .bearer(let token):
            return "Bearer \(token)"

        case .digest(let params):
            let value = params
                .sorted { $0.key < $1.key }
                .map { "\($0.key)=\"\($0.value)\"" }
                .joined(separator: ", ")
            return "Digest \(value)"

        case .negotiate(let token):
            return "Negotiate \(token)"
            
        case .token(let token):
            return "token \(token)"
        }
    }

    var scheme: String {
        switch self {
        case .basic: return "Basic"
        case .bearer: return "Bearer"
        case .digest: return "Digest"
        case .negotiate: return "Negotiate"
        case .token: return "token"
        }
    }
}
