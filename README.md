# KTVHTTPCache

![Cocoapods Version](https://img.shields.io/cocoapods/v/KTVHTTPCache) ![Cocoapods License](https://img.shields.io/cocoapods/l/KTVHTTPCache?color=red) ![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20tvOS%20%7C%20macOS-blue) ![SPM Compatible](https://img.shields.io/badge/SPM-compatible-brightgreen)

KTVHTTPCache is a powerful HTTP media caching framework that supports streaming, preloading, HLS, and AirPlay. It works with AVPlayer and any other HTTP-based player without coupling.

- [中文版](https://github.com/ChangbaDevs/KTVHTTPCache/blob/master/README_CN.md)


## How It Works

KTVHTTPCache spins up a local HTTP proxy server. You convert your media URL to a proxy URL — the player connects to the proxy, which transparently downloads and caches content in slices. Already-cached slices are served from disk; only missing ranges are fetched from the network.

```
Player → Proxy Server (localhost) → Network / Disk Cache
```

![KTVHTTPCache Flow Chart](https://github.com/ChangbaDevs/KTVHTTPCache/blob/master/documents/flow-chart.jpg?raw=true)


## Features

- Play, download, and cache simultaneously during playback
- Slice-level caching — only uncached byte ranges hit the network
- HLS (m3u8) support with segment-level caching
- AirPlay support
- URL normalization / mapping for auth-token URLs
- Preloading API with progress callbacks
- Thread-safe; multiple concurrent requests supported
- Detailed logging and error tracking
- Cache size management — evicts oldest cached data first when the size limit is reached
- No player dependency — works with AVPlayer, FFmpeg-based players, etc.


## Requirements

| Platform | Minimum |
|----------|---------|
| iOS      | 17.0    |
| tvOS     | 17.0    |
| macOS    | 14.0    |

> The Objective-C library (`KTVHTTPCache` target) also compiles on iOS 12+ / macOS 10.15+ when integrated via CocoaPods.


## Supported Formats

Any HTTP-transported resource:

- **Video**: MP4, TS, MOV, MXF, MPG, FLV, WMV, AVI, M4V, MKV, and more
- **Audio**: MP3, AAC, WAV, FLAC, OGG, M4A, and more
- **Streaming**: HLS (.m3u8) with segment caching


## Installation

### Swift Package Manager

In `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/ChangbaDevs/KTVHTTPCache.git", from: "3.1.0")
]
```

Then add the product you need to your target:

```swift
// Objective-C only
.product(name: "KTVHTTPCache", package: "KTVHTTPCache")

// Swift + SwiftUI wrapper (includes KTVHTTPCache)
.product(name: "KTVHTTPCacheSwift", package: "KTVHTTPCache")
```

Or add via Xcode: **File → Add Package Dependencies** and paste the repo URL.

### CocoaPods

```ruby
pod 'KTVHTTPCache', '~> 3.1.0'
```

Then run `pod install`.


## Quick Start

### SwiftUI (Recommended)

```swift
import SwiftUI
import KTVHTTPCacheSwift

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .ktvHTTPCache()  // starts the proxy automatically
        }
    }
}

struct PlayerView: View {
    @Environment(\.ktvCache) private var cache
    let url = URL(string: "https://example.com/video.mp4")!

    var body: some View {
        VideoPlayer(player: AVPlayer(url: cache.proxyURL(for: url)))
    }
}
```

### Swift

```swift
import KTVHTTPCacheSwift

let cache = KTVHTTPCacheClient.shared

// Start the proxy server once (e.g. in AppDelegate or on first use)
try cache.start()

// Convert to proxy URL before handing to AVPlayer
let proxyURL = cache.proxyURL(for: originalURL)
let player = AVPlayer(url: proxyURL)
```

### Objective-C

```objc
#import <KTVHTTPCache/KTVHTTPCache.h>

// Start the proxy server
NSError *error;
[KTVHTTPCache proxyStart:&error];

// Convert to proxy URL
NSURL *proxyURL = [KTVHTTPCache proxyURLWithOriginalURL:originalURL];

// Use with AVPlayer
AVPlayer *player = [AVPlayer playerWithURL:proxyURL];
```


## SwiftUI Integration

### Environment injection

Use `.ktvHTTPCache()` on your root view to inject a `KTVHTTPCacheClient` into the environment and start the proxy automatically.

```swift
ContentView()
    .ktvHTTPCache()                       // uses KTVHTTPCacheClient.shared, autoStart: true
    .ktvHTTPCache(autoStart: false)       // inject but don't start automatically
    .ktvHTTPCache(myCustomClient)         // inject a custom instance
```

Access it anywhere in the view hierarchy:

```swift
@Environment(\.ktvCache) private var cache
```

### Observing proxy state

`KTVHTTPCacheClient` is `@Observable`, so SwiftUI views update automatically:

```swift
struct StatusView: View {
    @Environment(\.ktvCache) private var cache

    var body: some View {
        VStack {
            Label(
                cache.isRunning ? "Proxy running" : "Proxy stopped",
                systemImage: cache.isRunning ? "network" : "network.slash"
            )
            Text("Cache: \(ByteCountFormatter.string(fromByteCount: cache.totalCacheSize, countStyle: .file))")
        }
    }
}
```


## Swift API Reference

### `KTVHTTPCacheClient`

```swift
@Observable
public final class KTVHTTPCacheClient {

    // MARK: Singleton
    public static let shared: KTVHTTPCacheClient

    // MARK: State (observed by SwiftUI automatically)
    public private(set) var isRunning: Bool
    public private(set) var totalCacheSize: Int64

    // MARK: Proxy
    public func start() throws                                                  // starts local proxy
    public func stop()                                                          // stops local proxy
    public func proxyURL(for originalURL: URL) -> URL                          // localhost-bound proxy URL
    public func proxyURL(for originalURL: URL, bindToLocalhost: Bool) -> URL   // LAN-visible proxy URL
    public func isProxyURL(_ url: URL) -> Bool
    public func originalURL(from proxyURL: URL) -> URL

    // MARK: Cache inspection
    public func completeFileURL(for url: URL) -> URL?           // non-nil only when fully cached
    public func cacheItem(for url: URL) -> KTVHCDataCacheItem?
    public func allCacheItems() -> [KTVHCDataCacheItem]

    // MARK: Cache management
    public func deleteCache(for url: URL)
    public func deleteAllCaches()
    public func refreshCacheSize()
    public func setMaxCacheSize(_ bytes: Int64)                 // default 500 MB

    // MARK: Precache
    public func precache(url: URL) -> AsyncStream<Double>       // yields 0.0–1.0 progress
    public func precache(urls: [URL]) async                     // concurrent precache of multiple URLs

    // MARK: Download configuration
    public func setTimeoutInterval(_ interval: TimeInterval)
    public func setWhitelistHeaderKeys(_ keys: [String])
    public func setAdditionalHeaders(_ headers: [String: String])
    public func setURLConverter(_ converter: @escaping (URL) -> URL)
}
```


## Objective-C API Reference

### Proxy Server

```objc
// Start / stop
+ (BOOL)proxyStart:(NSError **)error;
+ (void)proxyStop;
+ (BOOL)proxyIsRunning;

// URL conversion
+ (NSURL *)proxyURLWithOriginalURL:(NSURL *)URL;
+ (NSURL *)proxyURLWithOriginalURL:(NSURL *)URL bindToLocalhost:(BOOL)bindToLocalhost;
+ (NSURL *)proxyOriginalURLWithURL:(NSURL *)URL;
+ (BOOL)proxyIsProxyURL:(NSURL *)URL;

// Port (default: 0 = auto)
+ (void)proxySetPort:(UInt16)port;
```

### Cache

```objc
// Inspect
+ (NSURL *)cacheCompleteFileURLWithURL:(NSURL *)URL;        // nil unless fully cached
+ (KTVHCDataCacheItem *)cacheCacheItemWithURL:(NSURL *)URL;
+ (NSArray<KTVHCDataCacheItem *> *)cacheAllCacheItems;
+ (long long)cacheTotalCacheLength;
+ (long long)cacheMaxCacheLength;

// Manage
+ (void)cacheSetMaxCacheLength:(long long)maxCacheLength;   // default 500 MB
+ (void)cacheDeleteCacheWithURL:(NSURL *)URL;
+ (void)cacheDeleteAllCaches;
```

### Download

```objc
+ (void)downloadSetTimeoutInterval:(NSTimeInterval)timeoutInterval;
+ (void)downloadSetWhitelistHeaderKeys:(NSArray<NSString *> *)whitelistHeaderKeys;
+ (void)downloadSetAdditionalHeaders:(NSDictionary<NSString *, NSString *> *)additionalHeaders;
+ (void)downloadSetAcceptableContentTypes:(NSArray<NSString *> *)acceptableContentTypes;
+ (void)downloadSetUnacceptableContentTypeDisposer:(BOOL(^)(NSURL *URL, NSString *contentType))unacceptableContentTypeDisposer;
```

### Logging

```objc
+ (void)logSetConsoleLogEnable:(BOOL)consoleLogEnable;
+ (void)logSetRecordLogEnable:(BOOL)recordLogEnable;
+ (NSURL *)logRecordLogFileURL;
+ (void)logDeleteRecordLogFile;
+ (NSError *)logErrorForURL:(NSURL *)URL;
+ (NSDictionary<NSURL *, NSError *> *)logErrors;
```


## Detailed Usage

### Preloading / Precaching

Download content into cache before AVPlayer requests it to eliminate initial buffering. Precached bytes are stored in the same cache used by the proxy, so when AVPlayer connects via proxy URL the data is served from disk immediately.

#### SwiftUI (Recommended)

`precache(url:)` returns an `AsyncStream<Double>` that yields progress from `0.0` to `1.0`. If the URL is already fully cached it yields `1.0` immediately without a network request.

**Single URL**

```swift
struct VideoRowView: View {
    let url: URL
    @Environment(\.ktvCache) private var cache
    @State private var progress: Double = 0

    var body: some View {
        VStack(alignment: .leading) {
            Text(url.lastPathComponent)
            ProgressView(value: progress)
                .opacity(progress >= 1 ? 0 : 1)
        }
        .task {
            for await p in cache.precache(url: url) {
                progress = p
            }
        }
    }
}
```

**Multiple URLs concurrently**

```swift
.task {
    await cache.precache(urls: playlistURLs)
}
```

**Precache next video while current one is playing**

```swift
struct PlayerView: View {
    let playlist: [URL]
    @State private var currentIndex = 0
    @Environment(\.ktvCache) private var cache

    var body: some View {
        CachedVideoPlayer(url: playlist[currentIndex])
            .task(id: currentIndex) {
                let next = currentIndex + 1
                guard next < playlist.count else { return }
                for await _ in cache.precache(url: playlist[next]) {}
            }
    }
}
```

#### Objective-C / Swift (low-level)

Use `KTVHCDataLoader` directly when you need fine-grained control, such as preloading only a specific byte range.

**Swift**

```swift
import KTVHTTPCache

let request = KTVHCDataRequest(url: url, headers: ["Range": "bytes=0-1048575"])  // preload 1 MB
let loader = KTVHTTPCache.cacheLoader(with: request)
loader?.delegate = self
loader?.prepare()
```

**Objective-C**

```objc
NSDictionary *headers = @{@"Range": @"bytes=0-1048575"};   // preload 1 MB
KTVHCDataRequest *request = [[KTVHCDataRequest alloc] initWithURL:URL headers:headers];
KTVHCDataLoader *loader = [KTVHTTPCache cacheLoaderWithRequest:request];
loader.delegate = self;
[loader prepare];
```

Implement the delegate to track progress:

```objc
- (void)ktv_loaderDidFinish:(KTVHCDataLoader *)loader {
    // Preload complete — safe to start playback
}

- (void)ktv_loader:(KTVHCDataLoader *)loader didChangeProgress:(double)progress {
    NSLog(@"Preload progress: %.1f%%", progress * 100);
}

- (void)ktv_loader:(KTVHCDataLoader *)loader didFailWithError:(NSError *)error {
    NSLog(@"Preload failed: %@", error);
}
```

### HLS Preloading

```objc
KTVHCDataRequest *request = [[KTVHCDataRequest alloc] initWithURL:m3u8URL headers:nil];
KTVHCDataHLSLoader *loader = [KTVHTTPCache cacheHLSLoaderWithRequest:request];
loader.delegate = self;
[loader prepare];
```

### AirPlay

The proxy binds to `127.0.0.1` by default, which prevents AirPlay (AirPlay uses the LAN IP). Set `bindToLocalhost: NO` to enable it:

```swift
// Swift
let proxyURL = cache.proxyURL(for: originalURL, bindToLocalhost: false)
```

```objc
// Objective-C
NSURL *proxyURL = [KTVHTTPCache proxyURLWithOriginalURL:originalURL bindToLocalhost:NO];
```

> **Note**: Setting `bindToLocalhost: NO` exposes the proxy on the local network. Only use this when AirPlay or LAN streaming is required.

### URL Normalization

If a URL contains dynamic tokens (auth, CDN params) that change but point to the same content, normalize it before caching so all variants share one cache entry:

```swift
// Swift
cache.setURLConverter { url in
    var components = URLComponents(url: url, resolvingAgainstBaseURL: false)!
    components.queryItems = components.queryItems?.filter { $0.name != "token" }
    return components.url ?? url
}
```

```objc
// Objective-C
[KTVHTTPCache encodeSetURLConverter:^NSURL *(NSURL *URL) {
    NSURLComponents *components = [NSURLComponents componentsWithURL:URL resolvingAgainstBaseURL:NO];
    NSMutableArray *items = [components.queryItems mutableCopy];
    [items filterUsingPredicate:[NSPredicate predicateWithFormat:@"name != 'token'"]];
    components.queryItems = items;
    return components.URL ?: URL;
}];
```

> ⚠️ This block is called frequently. Keep it lightweight.

### Cache Management

```swift
// Swift
let cache = KTVHTTPCacheClient.shared

// Set max cache to 1 GB
cache.setMaxCacheSize(1_073_741_824)

// Check if a URL is fully cached (can be played offline)
if let fileURL = cache.completeFileURL(for: videoURL) {
    let player = AVPlayer(url: fileURL)
}

// List all cache entries
for item in cache.allCacheItems() {
    print("\(item.url) — cached \(item.cacheLength)/\(item.totalLength) bytes")
}

// Delete specific or all caches
cache.deleteCache(for: videoURL)
cache.deleteAllCaches()
```

### Network Configuration

```objc
// Extend the default 30s timeout
[KTVHTTPCache downloadSetTimeoutInterval:60];

// Forward custom headers to the origin server
[KTVHTTPCache downloadSetAdditionalHeaders:@{@"Authorization": @"Bearer xxx"}];

// Allow additional Content-Types
[KTVHTTPCache downloadSetAcceptableContentTypes:@[@"application/x-mpegURL", @"video/webm"]];

// Custom logic for unrecognized Content-Types
[KTVHTTPCache downloadSetUnacceptableContentTypeDisposer:^BOOL(NSURL *URL, NSString *contentType) {
    // Return YES to allow, NO to reject
    return [contentType hasPrefix:@"video/"];
}];
```

### Logging and Debugging

```swift
// Swift
KTVHTTPCache.logSetConsoleLogEnable(true)   // print to console
KTVHTTPCache.logSetRecordLogEnable(true)    // write to file

if let logURL = KTVHTTPCache.logRecordLogFileURL() {
    print("Log file: \(logURL.path)")
}

// Check per-URL errors
if let error = KTVHTTPCache.logError(forURL: videoURL) {
    print("Error: \(error)")
}
```

```objc
// Objective-C
[KTVHTTPCache logSetConsoleLogEnable:YES];
[KTVHTTPCache logSetRecordLogEnable:YES];

NSURL *logURL = [KTVHTTPCache logRecordLogFileURL];
NSError *urlError = [KTVHTTPCache logErrorForURL:videoURL];
```

### Error Codes

| Code | Constant | Meaning |
|------|----------|---------|
| -192700 | `KTVHCErrorCodeException` | Unexpected exception |
| -192701 | `KTVHCErrorCodeNotEnoughDiskSpace` | Disk full, cache eviction failed |
| -192702 | `KTVHCErrorCodeResponseClass` | Unexpected response class |
| -192703 | `KTVHCErrorCodeResponseStatusCode` | HTTP error status code |
| -192704 | `KTVHCErrorCodeResponseContentType` | Content-Type not accepted |
| -192705 | `KTVHCErrorCodeResponseContentLength` | Content-Length mismatch |


## Caching Strategy

KTVHTTPCache stores data in byte-range slices. When a request arrives for range `A–B`, the framework computes which sub-ranges are already on disk and only fetches the gaps from the network. This means:

- **Seeking is instant** for already-played segments
- **Resumed downloads** pick up exactly where they left off
- **Shared cache**: preloaded bytes are reused during playback of the same URL


## Architecture

```
KTVHTTPCache (facade)
├── KTVHCHTTPServer         — local HTTP proxy server (CocoaHTTPServer)
├── KTVHCDataStorage        — cache read/write engine
│   ├── KTVHCDataReader     — streaming read for the player
│   ├── KTVHCDataLoader     — preloading
│   ├── KTVHCDataHLSLoader  — HLS segment preloading
│   ├── KTVHCDataUnit       — per-URL cache entry
│   └── KTVHCDataUnitPool   — in-memory index of all cache entries
├── KTVHCDownload           — URLSession-based network layer
└── KTVHCTools              — URL encoding, path management, HLS parsing
```


## License

KTVHTTPCache is released under the **MIT License**. See [LICENSE](LICENSE) for details.


## Author

- GitHub: [Single](https://github.com/libobjc)
- Email: libobjc@gmail.com


## Related Projects

- [SGPlayer](https://github.com/libobjc/SGPlayer) — A powerful media player for iOS, macOS, and tvOS.
- [KTVVideoProcess](https://github.com/ChangbaDevs/KTVVideoProcess) — High-performance video effects processing framework.
