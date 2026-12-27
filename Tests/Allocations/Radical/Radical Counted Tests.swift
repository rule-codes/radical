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
            Self.record("Radical.init(radicand:degree:)", expected: 20) {
                do throws(Rational.Error) {
                    Benchmark.consume(try Radical(radicand: two, degree: 2))
                } catch {}
            }
            Self.record("Radical.raised(to:)", expected: 35) {
                do throws(Rational.Error) {
                    Benchmark.consume(try whole.raised(to: half))
                } catch {}
            }
            Self.record("Radical.multiplied(by:)", expected: 142) {
                do throws(Rational.Error) {
                    Benchmark.consume(try root.multiplied(by: cube))
                } catch {}
            }
            Self.record("Radical.scaled(by:)", expected: 61) {
                do throws(Rational.Error) {
                    Benchmark.consume(try root.scaled(by: two))
                } catch {}
            }
            Self.record("Radical.approximation", expected: 0) { Benchmark.consume(root.approximation) }
            Self.record("Radical.rational", expected: 0) { Benchmark.consume(whole.rational) }
        }
    }
#endif
