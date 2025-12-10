# NetworkKitAsyncHTTPClient

An [async-http-client](https://github.com/swift-server/async-http-client) driver for [NetworkKit](https://github.com/the-braveknight/network-kit). Ideal for server-side Swift applications (Vapor, Hummingbird) where URLSession isn't available or optimal.

## Installation

Add NetworkKitAsyncHTTPClient to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/the-braveknight/network-kit-async-http-client.git", from: "1.0.0")
]
```

Add the target dependency:

```swift
.target(
    name: "YourTarget",
    dependencies: [
        .product(name: "NetworkKitAsyncHTTPClient", package: "network-kit-async-http-client"),
    ]
)
```

## Quick Start

### 1. Define your service

```swift
import NetworkKit
import NetworkKitAsyncHTTPClient

struct MyAPIService: HTTPAsyncHTTPClientService {
    let baseURL = "https://api.example.com"
    // httpClient defaults to .shared
}
```

### 2. Create a request

```swift
// Simple GET request
let request = Get<User>("users", "42")

// POST request with headers and body
let request = Post<User>("users")
    .headers {
        Authorization(.bearer(token: "token123"))
        ContentType(.json)
    }
    .body(CreateUserInput(name: "John", email: "john@example.com"))
```

### 3. Load the request

```swift
let service = MyAPIService()
let response = try await service.load(request)
print(response.body.name)
print(response.status) // HTTPResponse.Status
```

### Custom HTTPClient

```swift
import AsyncHTTPClient

struct MyAPIService: HTTPAsyncHTTPClientService {
    let baseURL = "https://api.example.com"
    let httpClient: HTTPClient
}

let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
let service = MyAPIService(httpClient: httpClient)

// Remember to shutdown custom clients when done
try await httpClient.shutdown()
```

## Custom Encoder & Decoder

```swift
struct MyAPIService: HTTPAsyncHTTPClientService {
    let baseURL = "https://api.example.com"

    var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
```

## Related Packages

- [NetworkKit](https://github.com/the-braveknight/network-kit) - Core request building library
- [NetworkKitFoundation](https://github.com/the-braveknight/network-kit) - URLSession driver (included in NetworkKit)

## License

NetworkKitAsyncHTTPClient is released under the MIT License.
