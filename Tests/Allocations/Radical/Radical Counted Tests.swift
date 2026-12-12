#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Radical
    import Testing

    extension Allocations {
        @Test
        func `Radical from rationals, and its arithmetic`() throws {
            let two: Rational = 2
            let half = try Rational(numerator: 1, denominator: 2)
            let root = try Radical(radicand: two, degree: 2)
            let cube = try Radical(radicand: two, degree: 3)
            let whole = Radical(two)
            Self.record("Radical.init(_:)", expected: 0) { Benchmark.consume(Radical(two)) }
            Self.record("Radical.init(radicand:degree:)", expected: 0) {
                Benchmark.consume(try? Radical(radicand: two, degree: 2))
            }
            Self.record("Radical.raised(to:)", expected: 0) { Benchmark.consume(try? whole.raised(to: half)) }
            Self.record("Radical.multiplied(by:)", expected: 0) { Benchmark.consume(try? root.multiplied(by: cube)) }
            Self.record("Radical.scaled(by:)", expected: 0) { Benchmark.consume(root.scaled(by: two)) }
            Self.record("Radical.approximation", expected: 0) { Benchmark.consume(root.approximation) }
            Self.record("Radical.rational", expected: 0) { Benchmark.consume(whole.rational) }
        }
    }
#endif
