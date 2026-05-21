import SwiftUI
import KTVHTTPCache

// MARK: - Environment

extension EnvironmentValues {
    /// The KTVHTTPCacheClient available in the SwiftUI environment.
    @Entry public var ktvCache: KTVHTTPCacheClient = .shared
}

// MARK: - View modifier

extension View {
    /// Injects a KTVHTTPCacheClient into the environment and optionally starts the proxy.
    ///
    /// Usage:
    /// ```swift
    /// ContentView()
    ///     .ktvHTTPCache()
    /// ```
    public func ktvHTTPCache(
        _ client: KTVHTTPCacheClient = .shared,
        autoStart: Bool = true
    ) -> some View {
        modifier(KTVHTTPCacheModifier(client: client, autoStart: autoStart))
    }
}

private struct KTVHTTPCacheModifier: ViewModifier {
    let client: KTVHTTPCacheClient
    let autoStart: Bool

    func body(content: Content) -> some View {
        content
            .environment(\.ktvCache, client)
            .task { @MainActor in
                guard autoStart, !client.isRunning else { return }
                _ = try? client.start()
            }
    }
}
