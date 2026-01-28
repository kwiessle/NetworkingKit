//
//  Extensions.swift
//  NetworkingKit
//
//  Created by kiefer on 23/01/2026.
//

import Foundation

extension Data {
    var prettyPrintedJSON: String? {
        guard
            let object = try? JSONSerialization.jsonObject(with: self),
            let data = try? JSONSerialization.data(
                withJSONObject: object,
                options: [.prettyPrinted, .sortedKeys]
            ),
            let string = String(data: data, encoding: .utf8)
        else { return nil }

        return string
    }
}

extension String {
    func indented(by spaces: Int = 2) -> String {
        let pad = String(repeating: " ", count: spaces)
        return self
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { pad + $0 }
            .joined(separator: "\n")
    }
}
