import Radical
import Testing

enum `Radical Boundary Tests` {}

extension `Radical Boundary Tests` {
    @Suite
    struct `Radical boundaries` {
        @Test
        func `zero and one reduce to degree one`() throws {
            #expect(try Radical(radicand: 0, degree: 7).degree == 1)
            #expect(try Radical(radicand: 1, degree: 7).rational == 1)
        }

        @Test
        func `a non-positive degree or a negative radicand is rejected`() {
            #expect(throws: Rational.Error.unrepresentable) { try Radical(radicand: 2, degree: 0) }
            #expect(throws: Rational.Error.unrepresentable) { try Radical(radicand: 2, degree: -2) }
            #expect(throws: Rational.Error.unrepresentable) { try Radical(radicand: -4, degree: 2) }
        }

        @Test
        func `a negative rational keeps its sign at degree one`() {
            #expect(Radical(-8).rational == -8)
            #expect(Radical(-8).isNegative)
            #expect(!Radical(0).isNegative)
        }

        @Test
        func `roots of different degrees multiply at their least common degree`() throws {
            let product = try Radical(radicand: 2, degree: 2).multiplied(by: Radical(radicand: 2, degree: 3))
            #expect(product == (try Radical(radicand: 32, degree: 6)))
            #expect(product.rational == nil)
        }

        @Test
        func `a large prime degree stays irreducible`() throws {
            let root = try Radical(radicand: 2, degree: 1_000_003)
            #expect(root.degree == 1_000_003)
            #expect(abs(root.approximation - 1) < 1e-5)
        }

        @Test
        func `the numeric root is exact at its fixed points and monotone`() {
            #expect(Radical.root(0, degree: 3) == 0)
            #expect(Radical.root(1, degree: 3) == 1)
            #expect(Radical.root(27, degree: 3) == 3)
            #expect(Radical.root(0.25, degree: 2) == 0.5)
            #expect(Radical.root(.infinity, degree: 2) == .infinity)
            #expect(Radical.root(2, degree: 2) < Radical.root(3, degree: 2))
        }

        @Test
        func `a negative number has a numeric root of odd degree only`() {
            #expect(Radical.root(-27, degree: 3) == -3)
            #expect(Radical.root(-.infinity, degree: 3) == -.infinity)
            #expect(Radical.root(-4, degree: 2).isNaN)
            #expect(Radical.root(.nan, degree: 3).isNaN)
        }

        @Test
        func `a negative degree inverts the numeric root and degree zero has none`() {
            #expect(Radical.root(0.25, degree: -2) == 2)
            #expect(Radical.root(-8, degree: -3) == -0.5)
            #expect(Radical.root(0, degree: -2) == .infinity)
            #expect(Radical.root(4, degree: 0).isNaN)
        }

        @Test
        func `a numeric root whose degree is past the largest machine integer is one`() {
            for value in [Double.greatestFiniteMagnitude, .leastNonzeroMagnitude] {
                #expect(Radical.root(value, degree: UInt128(1) << 64) == 1)
                #expect(abs(Radical.root(value, degree: UInt.max) - 1) <= .ulpOfOne)
            }
            #expect(Radical.root(0, degree: UInt128(1) << 64) == 0)
        }

        @Test
        func `a degree past the largest machine integer is an overflow`() throws {
            let largest = try Radical(radicand: 2, degree: Int.max)
            #expect(throws: Rational.Error.overflow) { try Radical(radicand: 2, degree: UInt(Int.max) + 1) }
            #expect(throws: Rational.Error.overflow) { try largest.raised(to: Rational(numerator: 1, denominator: 3)) }
            #expect(throws: Rational.Error.overflow) { try largest.multiplied(by: Radical(radicand: 2, degree: Int.max - 1)) }
            #expect(throws: Rational.Error.overflow) {
                try Radical(2).raised(to: Rational(numerator: 1, denominator: Integer(Int.max) + 1))
            }
        }

        @Test
        func `the approximation of a negative radical is negative`() throws {
            #expect(Radical(-8).approximation == -8)
            #expect(try Radical(-27).raised(to: Rational(numerator: 1, denominator: 3)).approximation == -3)
        }

        @Test
        func `scaling by a rational is multiplying by it, zero included`() throws {
            let root = try Radical(radicand: 2, degree: 2)
            #expect(try root.scaled(by: -3) == root.multiplied(by: Radical(-3)))
            #expect(try root.scaled(by: 0) == Radical(0))
        }

        @Test
        func `every machine integer is an exponent`() throws {
            #expect(try Radical(1).raised(to: Rational(Int.min)).rational == 1)
            #expect(try Radical(-1).raised(to: Rational(Int.max)).rational == -1)
            #expect(try Radical(2).raised(to: -3).rational == Rational("1/8"))
            #expect(throws: Rational.Error.overflow) { try Radical(1).raised(to: Rational(Integer(Int.max) + 1)) }
        }
    }
}
