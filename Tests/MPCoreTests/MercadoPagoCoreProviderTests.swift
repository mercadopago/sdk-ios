//
//  MercadoPagoCoreProviderTests.swift
//  MercadoPagoSDK-iOS
//
//  Created by Samanta Albanez on 11/12/25.
//

@testable import MPCore
import XCTest

private final class FakeMercadoPagoCore: MercadoPagoCoreProtocol {}

/// Counts how many cores the provider built. `value` is only accessed while holding `lock`.
private final class BuildCounter: @unchecked Sendable {
    private let lock = NSLock()
    private var count = 0

    func increment() {
        lock.lock()
        defer { lock.unlock() }
        count += 1
    }

    var value: Int {
        lock.lock()
        defer { lock.unlock() }
        return count
    }
}

final class MercadoPagoCoreProviderTests: XCTestCase {
    private func makeSUT() -> (sut: MercadoPagoCoreProvider, builds: BuildCounter) {
        let builds = BuildCounter()
        let sut = MercadoPagoCoreProvider(build: { _, _ in
            builds.increment()
            return FakeMercadoPagoCore()
        })
        return (sut, builds)
    }

    func test_core_WhenKeyIsEmpty_ShouldReturnNilAndBuildNothing() {
        let (sut, builds) = makeSUT()

        XCTAssertNil(sut.core(forPublicKey: ""))
        XCTAssertEqual(builds.value, 0)
    }

    func test_core_WhenKeyIsBlank_ShouldReturnNilAndBuildNothing() {
        let (sut, builds) = makeSUT()

        XCTAssertNil(sut.core(forPublicKey: "   \n "))
        XCTAssertEqual(builds.value, 0)
    }

    func test_core_WhenKeyIsValid_ShouldBuildOnce() {
        let (sut, builds) = makeSUT()

        let core = sut.core(forPublicKey: "TEST-0000000000000000-000000")

        XCTAssertNotNil(core)
        XCTAssertEqual(builds.value, 1)
    }

    func test_core_WhenKeyDoesNotChange_ShouldReuseTheSameInstance() {
        let (sut, builds) = makeSUT()

        let first = sut.core(forPublicKey: "TEST-0000000000000000-000000")
        let second = sut.core(forPublicKey: "TEST-0000000000000000-000000")

        XCTAssertTrue(first === second)
        XCTAssertEqual(builds.value, 1)
    }

    func test_core_WhenKeyChanges_ShouldBuildAnotherInstance() {
        let (sut, builds) = makeSUT()

        let first = sut.core(forPublicKey: "TEST-0000000000000000-000000")
        let second = sut.core(forPublicKey: "TEST-1111111111111111-111111")

        XCTAssertFalse(first === second)
        XCTAssertEqual(builds.value, 2)
    }

    func test_core_WhenKeyChanges_ShouldReleaseThePreviousInstanceOnceNoCallerHoldsIt() {
        let (sut, _) = makeSUT()

        var held = sut.core(forPublicKey: "TEST-0000000000000000-000000")
        weak var previous = held
        _ = sut.core(forPublicKey: "TEST-1111111111111111-111111")

        XCTAssertNotNil(previous, "a caller still holds the previous instance")

        held = nil

        XCTAssertNil(previous, "the provider must not keep the previous instance alive")
    }

    func test_core_WhenKeyHasSurroundingWhitespace_ShouldTreatItAsTheSameKey() {
        let (sut, builds) = makeSUT()

        let first = sut.core(forPublicKey: "TEST-0000000000000000-000000")
        let second = sut.core(forPublicKey: "  TEST-0000000000000000-000000  ")

        XCTAssertTrue(first === second)
        XCTAssertEqual(builds.value, 1)
    }

    func test_core_WhenBuilderReturnsNil_ShouldReturnNil() {
        let sut = MercadoPagoCoreProvider(build: { _, _ in nil })

        XCTAssertNil(sut.core(forPublicKey: "TEST-0000000000000000-000000"))
    }

    func test_mercadoPagoCore_WhenSDKIsNotInitialized_ShouldReturnNil() {
        let container = CoreDependencyContainer()

        XCTAssertNil(container.mercadoPagoCore)
    }
}
