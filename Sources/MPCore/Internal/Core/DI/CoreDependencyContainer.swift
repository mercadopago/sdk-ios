//
//  CoreDependencyContainer.swift
//  MercadoPagoSDK-iOS
//
//  Created by Guilherme Prata Costa on 05/02/25.
//

import Foundation
#if SWIFT_PACKAGE
    import MPAnalytics
    internal import MercadoPagoCore
#endif

package protocol HasNoDependency: Sendable {}

/// Protocol combining core SDK dependencies for analytics and networking
typealias DI = Sendable & HasNoDependency & HasAnalytics & HasNetwork & HasFingerPrint & HasErrorObservability
    & HasMercadoPagoCore

/// Main dependency container managing SDK services
///
/// Example usage:
/// ```swift
/// class Example {
///     typealias Dependency = HasNetwork
///     let dependencies: Dependency
///
///     init(dependencies: Dependency = CoreDependencyContainer.shared) {
///         self.dependencies = dependencies
///     }
///
///     func exampleCall() {
///        dependencies.networkService...
///     }
/// }
/// ```
package final class CoreDependencyContainer: DI {
    /// Network service for handling API requests
    package let networkService: NetworkServiceProtocol

    /// Analytics service for tracking SDK events
    package var analytics: AnalyticsInterface {
        return MPAnalytics()
    }

    package let fingerPrint: FingerPrintProtocol

    /// Internal best-effort reporter shared by the Open Platform SDK products.
    package let errorObservability: any ErrorObservabilityReporting

    /// Shared KMP core, or `nil` before `MercadoPagoSDK.initialize` (there is no public key yet).
    package var mercadoPagoCore: (any MercadoPagoCoreProtocol)? {
        let publicKey = MercadoPagoSDK.shared.getPublicKey()
        guard !publicKey.isEmpty else { return nil }
        return coreProvider.core(forPublicKey: publicKey)
    }

    private let coreProvider: MercadoPagoCoreProvider

    /// Shared singleton instance of the container
    package static let shared = CoreDependencyContainer()

    /// Private initializer configuring default services
    package init(
        networkService: NetworkServiceProtocol = NetworkService(),
        errorObservability: any ErrorObservabilityReporting = NativeErrorReporter(),
        coreProvider: MercadoPagoCoreProvider = MercadoPagoCoreProvider()
    ) {
        self.networkService = networkService
        self.fingerPrint = FingerPrint()
        self.errorObservability = errorObservability
        self.coreProvider = coreProvider
    }
}
