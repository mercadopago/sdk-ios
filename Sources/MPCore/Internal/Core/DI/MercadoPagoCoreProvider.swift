//
//  MercadoPagoCoreProvider.swift
//  MercadoPagoSDK-iOS
//
//  Created by Samanta Albanez on 11/12/25.
//

import Foundation
#if SWIFT_PACKAGE
    internal import MercadoPagoCore
#endif

/// Builds and caches the shared KMP core for the current public key.
package final class MercadoPagoCoreProvider: Sendable {
    /// `publicKey` and `core` are only accessed while holding `lock`.
    private final class State: @unchecked Sendable {
        let lock = NSLock()
        var publicKey: String?
        var core: (any MercadoPagoCoreProtocol)?
    }

    private let state = State()

    /// Injected so tests do not build the real core.
    private let build: @Sendable (String, String) -> (any MercadoPagoCoreProtocol)?

    private let productID: String

    package convenience init(productID: String = MPSDKProduct.id) {
        self.init(productID: productID, build: MercadoPagoCoreProvider.makeCore)
    }

    package init(
        productID: String = MPSDKProduct.id,
        build: @escaping @Sendable (String, String) -> (any MercadoPagoCoreProtocol)?
    ) {
        self.productID = productID
        self.build = build
    }

    /// Returns the core for the given public key, reusing the cached instance while the key is the same.
    ///
    /// When the key changes, the provider builds a new instance and drops its reference to the old
    /// one without closing it, because a caller may still be using it. ARC releases it once the last
    /// caller lets go.
    ///
    /// - Parameter publicKey: The public key configured in `MercadoPagoSDK.initialize`.
    /// - Returns: The core instance, or `nil` when the key is blank or the core cannot be built.
    package func core(forPublicKey publicKey: String) -> (any MercadoPagoCoreProtocol)? {
        let trimmed = publicKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        state.lock.lock()
        defer { state.lock.unlock() }

        if state.publicKey == trimmed, let cached = state.core {
            return cached
        }

        state.core = nil
        state.publicKey = nil

        guard let built = build(trimmed, productID) else {
            return nil
        }

        state.publicKey = trimmed
        state.core = built
        return built
    }

    private static func makeCore(publicKey: String, productID: String) -> (any MercadoPagoCoreProtocol)? {
        #if SWIFT_PACKAGE
            let builder = MercadoPagoCore.Builder(publicKey: publicKey, productId: productID)
            guard let core = try? builder.build() else { return nil }
            return MercadoPagoCoreHandle(core: core)
        #else
            // The CocoaPods build does not include the core, so the pod stays on the legacy path.
            return nil
        #endif
    }
}
