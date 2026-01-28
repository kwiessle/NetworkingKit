//
//  ResponseLogger.swift
//  NetworkingKit
//
//  Created by kiefer on 23/01/2026.
//


import Foundation

public enum Logger {

    public static func log(request: URLRequest, status: HTTPStatus, data: Data) {
        #if DEBUG
        let url = request.url?.absoluteString ?? "<nil>"
        let method = request.httpMethod ?? "<nil>"

        // Header line
        print("""
        
        ┌────────────────────────────────────────────────────
        │ \(statusEmoji(status)) \(method) \(url)
        │ Status: \(status.rawValue) \(status.description)
        └────────────────────────────────────────────────────
        """)

        // Headers
        if let headers = request.allHTTPHeaderFields, !headers.isEmpty {
            print("🧾 Headers:")
            for (k, v) in headers.sorted(by: { $0.key < $1.key }) {
                if isSensitiveHeader(k) {
                    print("  • \(k): <redacted>")
                } else {
                    print("  • \(k): \(v)")
                }
            }
        }

        // Body (request)
        if let body = request.httpBody {
            logBody(body, label: "📤 Request Body")
        }

        // Body (response)
        logBody(data, label: "📥 Response Body")

        print("────────────────────────────────────────────────────\n")
        #endif
    }

    // MARK: - Helpers

    private static func statusEmoji(_ status: HTTPStatus) -> String {
        switch status.rawValue {
        case 200..<300: return "✅"
        case 300..<400: return "➡️"
        case 400..<500: return "⚠️"
        case 500..<600: return "🔥"
        default: return "❓"
        }
    }

    private static func isSensitiveHeader(_ key: String) -> Bool {
        switch key.lowercased() {
        case "authorization", "cookie", "set-cookie":
            return true
        default:
            return false
        }
    }

    private static func logBody(_ data: Data, label: String) {
        guard !data.isEmpty else {
            print("\(label): <empty>")
            return
        }

        // JSON pretty
        if let pretty = data.prettyPrintedJSON {
            print("\(label) (JSON):")
            print(pretty.indented())
            return
        }

        // UTF-8 text
        if let text = String(data: data, encoding: .utf8) {
            print("\(label) (text):")
            print(text.indented())
            return
        }

        // Binary fallback
        print("\(label): <\(data.count) bytes binary>")
    }
}
