//
//  HTTPStatus.swift
//  NetworkingKit
//
//  Created by kiefer on 23/01/2026.
//


import Foundation

public enum HTTPStatus: Int, CaseIterable, Sendable {
    
    // MARK: - 1xx Informational
    case `continue` = 100
    case switchingProtocols = 101
    case processing = 102
    case earlyHints = 103

    // MARK: - 2xx Success
    case ok = 200
    case created = 201
    case accepted = 202
    case nonAuthoritativeInformation = 203
    case noContent = 204
    case resetContent = 205
    case partialContent = 206
    case multiStatus = 207
    case alreadyReported = 208
    case imUsed = 226

    // MARK: - 3xx Redirection
    case multipleChoices = 300
    case movedPermanently = 301
    case found = 302
    case seeOther = 303
    case notModified = 304
    case useProxy = 305
    case temporaryRedirect = 307
    case permanentRedirect = 308

    // MARK: - 4xx Client Error
    case badRequest = 400
    case unauthorized = 401
    case paymentRequired = 402
    case forbidden = 403
    case notFound = 404
    case methodNotAllowed = 405
    case notAcceptable = 406
    case proxyAuthenticationRequired = 407
    case requestTimeout = 408
    case conflict = 409
    case gone = 410
    case lengthRequired = 411
    case preconditionFailed = 412
    case payloadTooLarge = 413
    case uriTooLong = 414
    case unsupportedMediaType = 415
    case rangeNotSatisfiable = 416
    case expectationFailed = 417
    case imATeapot = 418
    case misdirectedRequest = 421
    case unprocessableEntity = 422
    case locked = 423
    case failedDependency = 424
    case tooEarly = 425
    case upgradeRequired = 426
    case preconditionRequired = 428
    case tooManyRequests = 429
    case requestHeaderFieldsTooLarge = 431
    case unavailableForLegalReasons = 451

    // MARK: - 5xx Server Error
    case internalServerError = 500
    case notImplemented = 501
    case badGateway = 502
    case serviceUnavailable = 503
    case gatewayTimeout = 504
    case httpVersionNotSupported = 505
    case variantAlsoNegotiates = 506
    case insufficientStorage = 507
    case loopDetected = 508
    case notExtended = 510
    case networkAuthenticationRequired = 511
    
}

extension HTTPStatus: CustomStringConvertible {
    
    public var description: String {
        return HTTPURLResponse.localizedString(forStatusCode: self.rawValue)
    }
}

public extension HTTPStatus {
    
    var isInformational: Bool { (100..<200).contains(rawValue) }
    var isSuccess: Bool { (200..<300).contains(rawValue) }
    var isRedirection: Bool { (300..<400).contains(rawValue) }
    var isClientError: Bool { (400..<500).contains(rawValue) }
    var isServerError: Bool { (500..<600).contains(rawValue) }
    
}
