import Foundation
import Observation
import KTVHTTPCache

/// Observable wrapper around KTVHTTPCache for use in SwiftUI apps.
@Observable
public final class KTVHTTPCacheClient {

    nonisolated(unsafe) public static let shared = KTVHTTPCacheClient()

    public private(set) var isRunning: Bool = false
    public private(set) var totalCacheSize: Int64 = 0

    private init() {
        isRunning = KTVHTTPCache.proxyIsRunning()
        totalCacheSize = KTVHTTPCache.cacheTotalCacheLength()
    }

    // MARK: - Proxy

    /// Starts the local HTTP proxy server.
    @MainActor
    public func start() throws {
        try KTVHTTPCache.proxyStart()
        isRunning = KTVHTTPCache.proxyIsRunning()
    }

    /// Stops the local HTTP proxy server.
    @MainActor
    public func stop() {
        KTVHTTPCache.proxyStop()
        isRunning = false
    }

    /// Converts a remote URL to a localhost proxy URL for caching.
    public func proxyURL(for originalURL: URL) -> URL {
        KTVHTTPCache.proxyURL(withOriginalURL: originalURL)
    }

    /// Converts a remote URL to a proxy URL, optionally binding to localhost.
    public func proxyURL(for originalURL: URL, bindToLocalhost: Bool) -> URL {
        KTVHTTPCache.proxyURL(withOriginalURL: originalURL, bindToLocalhost: bindToLocalhost)
    }

    /// Returns true if the given URL is a local proxy URL.
    public func isProxyURL(_ url: URL) -> Bool {
        KTVHTTPCache.proxyIsProxyURL(url)
    }

    /// Recovers the original remote URL from a proxy URL.
    public func originalURL(from proxyURL: URL) -> URL {
        KTVHTTPCache.proxyOriginalURL(with: proxyURL)
    }

    // MARK: - Cache

    /// Returns the on-disk file URL if the content is fully cached, otherwise nil.
    public func completeFileURL(for url: URL) -> URL? {
        KTVHTTPCache.cacheCompleteFileURL(with: url)
    }

    /// Returns metadata about the cached content for a given URL.
    public func cacheItem(for url: URL) -> KTVHCDataCacheItem? {
        KTVHTTPCache.cacheCacheItem(with: url)
    }

    /// Returns all cached items.
    public func allCacheItems() -> [KTVHCDataCacheItem] {
        KTVHTTPCache.cacheAllCacheItems() ?? []
    }

    /// Deletes the cached data for a specific URL.
    @MainActor
    public func deleteCache(for url: URL) {
        KTVHTTPCache.cacheDelete(with: url)
        totalCacheSize = KTVHTTPCache.cacheTotalCacheLength()
    }

    /// Deletes all cached data.
    @MainActor
    public func deleteAllCaches() {
        KTVHTTPCache.cacheDeleteAllCaches()
        totalCacheSize = 0
    }

    /// Refreshes the published `totalCacheSize` value.
    @MainActor
    public func refreshCacheSize() {
        totalCacheSize = KTVHTTPCache.cacheTotalCacheLength()
    }

    /// Sets the upper limit for total cache size in bytes.
    public func setMaxCacheSize(_ bytes: Int64) {
        KTVHTTPCache.cacheSetMaxCacheLength(bytes)
    }

    // MARK: - Precache

    /// Downloads and caches a URL in the background before AVPlayer requests it.
    /// Yields progress values from 0.0 to 1.0. Already-cached URLs yield 1.0 immediately.
    ///
    /// Usage:
    /// ```swift
    /// for await progress in cache.precache(url: videoURL) {
    ///     print("Precache progress: \(progress)")
    /// }
    /// ```
    public func precache(url: URL) -> AsyncStream<Double> {
        let (stream, continuation) = AsyncStream<Double>.makeStream()

        guard completeFileURL(for: url) == nil else {
            continuation.yield(1.0)
            continuation.finish()
            return stream
        }

        let request = KTVHCDataRequest(url: url, headers: [:])
        let loader = KTVHTTPCache.cacheLoader(with: request)
        let bridge = PrecacheLoaderBridge(continuation: continuation)
        loader?.delegate = bridge

        continuation.onTermination = { [bridge] _ in
            _ = bridge
            loader?.close()
        }

        loader?.prepare()
        return stream
    }

    /// Precaches multiple URLs concurrently.
    public func precache(urls: [URL]) async {
        await withTaskGroup(of: Void.self) { group in
            for url in urls {
                group.addTask {
                    for await _ in self.precache(url: url) {}
                }
            }
        }
    }

    // MARK: - Download configuration

    public func setTimeoutInterval(_ interval: TimeInterval) {
        KTVHTTPCache.downloadSetTimeoutInterval(interval)
    }

    public func setWhitelistHeaderKeys(_ keys: [String]) {
        KTVHTTPCache.downloadSetWhitelistHeaderKeys(keys)
    }

    public func setAdditionalHeaders(_ headers: [String: String]) {
        KTVHTTPCache.downloadSetAdditionalHeaders(headers)
    }

    /// Installs a URL converter that normalizes URLs before caching (e.g. strips auth tokens).
    public func setURLConverter(_ converter: @escaping (URL) -> URL) {
        KTVHTTPCache.encodeSetURLConverter { url in
            guard let url else { return nil }
            return converter(url)
        }
    }
}
