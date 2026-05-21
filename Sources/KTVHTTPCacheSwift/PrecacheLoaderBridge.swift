import Foundation
import KTVHTTPCache

final class PrecacheLoaderBridge: NSObject, KTVHCDataLoaderDelegate {
    private let continuation: AsyncStream<Double>.Continuation

    init(continuation: AsyncStream<Double>.Continuation) {
        self.continuation = continuation
    }

    func ktv_loaderDidFinish(_ loader: KTVHCDataLoader) {
        continuation.yield(1.0)
        continuation.finish()
    }

    func ktv_loader(_ loader: KTVHCDataLoader, didFailWithError error: (any Error)?) {
        continuation.finish()
    }

    func ktv_loader(_ loader: KTVHCDataLoader, didChangeProgress progress: Double) {
        continuation.yield(progress)
    }
}
