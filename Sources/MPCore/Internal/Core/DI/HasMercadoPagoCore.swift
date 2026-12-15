//
//  HasMercadoPagoCore.swift
//  MercadoPagoSDK-iOS
//
//  Created by Samanta Albanez on 11/12/25.
//

#if SWIFT_PACKAGE
    internal import MercadoPagoCore
#endif

/// The shared KMP core, seen by other targets only through this protocol.
///
/// `MercadoPagoCore` is imported with `internal import`, so it never appears in the package or
/// public interface of the SDK products.
package protocol MercadoPagoCoreProtocol: AnyObject, Sendable {}

#if SWIFT_PACKAGE
    /// Owns the Kotlin/Native core. As an actor, it keeps the core, which is not `Sendable`,
    /// isolated, so it can be shared across threads without an unchecked conformance.
    actor MercadoPagoCoreHandle: MercadoPagoCoreProtocol {
        private let core: MercadoPagoCore

        init(core: MercadoPagoCore) {
            self.core = core
        }
    }
#endif

/// A protocol that provides access to the shared KMP core.
package protocol HasMercadoPagoCore: Sendable {
    /// The core instance, or `nil` without a valid public key. In that case callers stay on the
    /// legacy path.
    var mercadoPagoCore: (any MercadoPagoCoreProtocol)? { get }
}
