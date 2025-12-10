# CLAUDE.md

This file provides guidance for Claude Code when working with the NetworkKitAsyncHTTPClient codebase.

## Project Overview

NetworkKitAsyncHTTPClient is a driver module for [NetworkKit](https://github.com/the-braveknight/network-kit) that uses SwiftNIO's [async-http-client](https://github.com/swift-server/async-http-client) to execute HTTP requests. It's designed for server-side Swift applications (Vapor, Hummingbird) where URLSession isn't available or optimal.

## Build Commands

```bash
# Build the project
swift build

# Run tests
swift test
```

## Architecture

### Main Protocol

- **`HTTPAsyncHTTPClientService`** - async-http-client implementation of NetworkKit's `HTTPService`. Requires `baseURL` (as `String`). Optional `httpClient` property defaults to `.shared`.

### Key Features

- Converts NetworkKit's `Request` types to `HTTPClientRequest`
- Converts `HTTPRequest.Method` to `HTTPMethod`
- Converts `HTTPClientResponse` headers to `HTTPFields`
- Default `httpClient` implementation (`.shared`)
- Default encoder/decoder implementations for `JSONEncoder`/`JSONDecoder`
- 10 MB response body limit
- 30 second timeout

## Directory Structure

```
Sources/
└── NetworkKitAsyncHTTPClient/
    └── HTTPAsyncHTTPClientService.swift    # Main protocol and implementation

Tests/
└── NetworkKitAsyncHTTPClientTests/
    └── HTTPAsyncHTTPClientServiceTests.swift
```

## Code Style

- Use `HTTPClient.shared` in tests (no shutdown required)
- Use `String` for `baseURL` (not `URL`)
- Keep `Sendable` conformance on all public types

## Testing

Tests are in `Tests/NetworkKitAsyncHTTPClientTests/`. Run with `swift test`.

The `TestService` struct is defined outside test methods for reuse across tests.

## Platform Support

- macOS 13+
- iOS 16+
- watchOS 9+
- tvOS 16+
- Linux

## Dependencies

- [NetworkKit](https://github.com/the-braveknight/network-kit) - Core request building types
- [async-http-client](https://github.com/swift-server/async-http-client) - SwiftNIO HTTP client
