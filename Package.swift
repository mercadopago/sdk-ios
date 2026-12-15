// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription
import Foundation

let package = Package(
    name: "MercadoPagoSDK",
    defaultLocalization: "es-AR",
    platforms: [
        .iOS(.v13)
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "CoreMethods",
            targets: ["CoreMethods"]
        ),
        .library(
            name: "MPApplePay",
            targets: ["MPApplePay"]
        ),
        .library(
            name: "MPExtended",
            targets: ["MPExtended"]
        ),
        .library(
            name: "MercadoPagoCheckout",
            targets: ["MercadoPagoCheckout"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.17.6")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "MPCore",
            dependencies: ["MPAnalytics", "DeviceFingerPrint", "MercadoPagoCore"]
        ),
        .target(
            name: "CoreMethods",
            dependencies: ["MPCore"]
        ),
        .target(
            name: "MPAnalytics"
        ),

        .binaryTarget(
            name: "DeviceFingerPrint",
            path: "Sources/Frameworks/DeviceFingerPrint.xcframework"
        ),

        .binaryTarget(
            name: "MercadoPagoCore",
            path: "Sources/Frameworks/MercadoPagoCore.xcframework"
        ),

        .target(
            name: "MercadoPagoCheckout",
            dependencies: ["MPComponents", "CoreMethods", "MPCore", "MPAnalytics"]
        ),
        .target(
            name: "MPComponents",
            dependencies: ["MPFoundation"]
        ),
        .target(
            name: "MPFoundation",
            dependencies: ["MPCore"],
            resources: [
              .process("Resources")
            ]
        ),

        .target(
            name: "MPApplePay",
            dependencies: ["MPCore", "DeviceFingerPrint"]
        ),

        .target(
            name: "MPExtended",
            dependencies: ["MPCore", "DeviceFingerPrint"]
        ),

        //Tests
        .target(
            name: "CommonTests",
            dependencies: ["MPCore"],
            path: "Tests/Common"
        ),
        .testTarget(
            name: "CoreMethodsTests",
            dependencies: ["CoreMethods", "CommonTests"]
        ),
        .testTarget(
            name: "AnalyticsTests",
            dependencies: ["MPAnalytics"]
        ),
        .testTarget(
            name: "MPCoreTests",
            dependencies: ["MPCore", "CommonTests"]
        ),
        .testTarget(
            name: "MPApplePayTests",
            dependencies: ["MPApplePay", "MPCore", "CommonTests"]
        ),
        .testTarget(
            name: "MPExtendedTests",
            dependencies: ["MPExtended", "MPCore", "CommonTests"]
        ),
        .testTarget(
            name: "SnapshotTests",
            dependencies: [
                "CoreMethods",
                "CommonTests",
                "MPComponents",
                "MercadoPagoCheckout",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing")
            ]
        ),
        .testTarget(
            name: "MercadoPagoCheckoutTests",
            dependencies: [
                "MercadoPagoCheckout",
                "CommonTests",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing")
            ]
        )
    ]
)
