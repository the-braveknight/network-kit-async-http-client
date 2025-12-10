//
//  HTTPAsyncHTTPClientService.swift
//  NetworkKitAsyncHTTPClient
//
//  Created by Zaid Rahhawi on 12/10/25.
//

import Foundation
import NetworkKit
import AsyncHTTPClient
import NIOCore
import NIOHTTP1
import HTTPTypes

/// An AsyncHTTPClient-based implementation of ``HTTPService``.
///
/// `HTTPAsyncHTTPClientService` uses SwiftNIO's `AsyncHTTPClient` to execute HTTP requests.
/// This is ideal for server-side Swift applications (Vapor, Hummingbird) where URLSession
/// isn't available or optimal.
///
/// ## Implementation Example
///
/// ```swift
/// struct MyAPIService: HTTPAsyncHTTPClientService {
///     let baseURL = "https://api.example.com"
///     let httpClient: HTTPClient
///
///     var encoder: JSONEncoder {
///         let encoder = JSONEncoder()
///         encoder.keyEncodingStrategy = .convertToSnakeCase
///         return encoder
///     }
///
///     var decoder: JSONDecoder {
///         let decoder = JSONDecoder()
///         decoder.keyDecodingStrategy = .convertFromSnakeCase
///         return decoder
///     }
/// }
/// ```
///
/// ## Usage Example
///
/// ```swift
/// let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
/// let service = MyAPIService(httpClient: httpClient)
///
/// let request = Get<User>("/users/42")
/// let response = try await service.load(request)
/// print("User: \(try response.body.name)")
///
/// // Remember to shutdown the client when done
/// try await httpClient.shutdown()
/// ```
public protocol HTTPAsyncHTTPClientService: HTTPService {
    /// The base URL for all requests sent through this service.
    var baseURL: String { get }

    /// The `HTTPClient` used to execute network requests.
    var httpClient: HTTPClient { get }
}

// MARK: - Default Implementations

extension HTTPAsyncHTTPClientService {
    public var httpClient: HTTPClient {
        .shared
    }
}

extension HTTPAsyncHTTPClientService where Encoder == JSONEncoder {
    public var encoder: JSONEncoder {
        JSONEncoder()
    }
}

extension HTTPAsyncHTTPClientService where Decoder == JSONDecoder {
    public var decoder: JSONDecoder {
        JSONDecoder()
    }
}

// MARK: - Load Implementation

extension HTTPAsyncHTTPClientService {
    public func load<R: Request>(_ request: R) async throws -> Response<R.ResponseBody> {
        let httpClientRequest = try buildHTTPClientRequest(for: request)
        let httpClientResponse = try await httpClient.execute(httpClientRequest, timeout: .seconds(30))

        var responseData = Data()
        
        for try await var chunk in httpClientResponse.body {
            if let bytes = chunk.readBytes(length: chunk.readableBytes) {
                responseData.append(contentsOf: bytes)
            }
        }
        
        let responseDecoder = request.components.decoder ?? decoder
        return Response(
            data: responseData,
            status: HTTPResponse.Status(code: Int(httpClientResponse.status.code)),
            headerFields: httpClientResponse.httpFields,
            decoder: responseDecoder
        )
    }

    private func buildHTTPClientRequest<R: Request>(for request: R) throws -> HTTPClientRequest {
        // Build the full URL
        var urlString = baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let requestPath = request.pathComponents.joined(separator: "/")
        if !requestPath.isEmpty {
            urlString += "/" + requestPath
        }

        // Add query items
        if !request.components.queryItems.isEmpty {
            let queryString = request.components.queryItems.map { query in
                if let value = query.value {
                    return "\(query.name)=\(value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? value)"
                } else {
                    return query.name
                }
            }.joined(separator: "&")
            urlString += "?" + queryString
        }

        var httpClientRequest = HTTPClientRequest(url: urlString)
        httpClientRequest.method = request.method.httpMethod

        // Set headers
        for field in request.components.headerFields {
            httpClientRequest.headers.add(name: field.name.rawName, value: field.value)
        }

        // Set body
        if let body = request.components.body {
            let requestEncoder = request.components.encoder ?? encoder
            let bodyData = try body.encode(using: requestEncoder)
            httpClientRequest.body = .bytes(ByteBuffer(bytes: bodyData))
        }

        return httpClientRequest
    }
}

// MARK: - HTTPRequest.Method Extension

extension HTTPRequest.Method {
    var httpMethod: HTTPMethod {
        switch self {
        case .get: return .GET
        case .post: return .POST
        case .put: return .PUT
        case .delete: return .DELETE
        case .patch: return .PATCH
        case .head: return .HEAD
        case .options: return .OPTIONS
        case .trace: return .TRACE
        case .connect: return .CONNECT
        default: return .RAW(value: rawValue)
        }
    }
}

// MARK: - HTTPClientResponse Extension

extension HTTPClientResponse {
    var httpFields: HTTPFields {
        var fields = HTTPFields()
        for header in headers {
            if let fieldName = HTTPField.Name(header.name) {
                fields[fieldName] = header.value
            }
        }
        return fields
    }
}
