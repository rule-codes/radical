public import Rational

public struct Radical: Hashable, Sendable {
    public let radicand: Rational
    public let degree: Int
    public let isNegative: Bool

    public init(_ value: Rational) {
        self.radicand = value.absolute
        self.degree = 1
        self.isNegative = value.numerator.isNegative
    }

    public init<Degree: BinaryInteger>(radicand: Rational, degree: Degree) throws(Rational.Error) {
        guard degree > 0, !radicand.numerator.isNegative else { throw .unrepresentable }
        guard let degree = Int(exactly: degree) else { throw .overflow }
        self.init(positive: radicand, degree: degree, negative: false)
    }

    internal init(positive radicand: Rational, degree: Int, negative: Bool) {
        var value = radicand
        var degree = degree
        if value.numerator.isZero || value.numerator == value.denominator { degree = 1 }
        var remaining = degree
        var prime = 2
        let limit = max(value.numerator.length, value.denominator.length)
        while prime <= remaining / prime && prime <= limit {
            if remaining % prime == 0 {
                while remaining % prime == 0 { remaining /= prime }
                while degree % prime == 0,
                    let root = value.root(prime)
                {
                    value = root
                    degree /= prime
                }
            }
            prime += 1
        }
        if remaining > 1, remaining <= limit,
            let root = value.root(remaining)
        {
            value = root
            degree /= remaining
        }
        self.radicand = value
        self.degree = degree
        self.isNegative = !value.numerator.isZero && negative
    }
}

extension Radical {
    public var rational: Rational? {
        guard degree == 1 else { return nil }
        return isNegative ? -radicand : radicand
    }
}

extension Radical {
    public func raised(to exponent: Rational) throws(Rational.Error) -> Self {
        guard let power = exponent.numerator.exactly(Int.self),
            let denominator = exponent.denominator.exactly(Int.self)
        else { throw .overflow }
        guard !isNegative || denominator % 2 == 1 else { throw .unrepresentable }
        let degree = degree.multipliedReportingOverflow(by: denominator)
        guard !degree.overflow else { throw .overflow }
        return Self(
            positive: try radicand.raised(to: power),
            degree: degree.partialValue,
            negative: isNegative && power % 2 != 0
        )
    }

    public func multiplied(by other: Self) throws(Rational.Error) -> Self {
        let common = Self.common(degree, other.degree)
        let (left, right) = (degree / common, other.degree / common)
        let product = left.multipliedReportingOverflow(by: other.degree)
        guard !product.overflow else { throw .overflow }
        let value = try radicand.raised(to: right) * other.radicand.raised(to: left)
        return Self(positive: value, degree: product.partialValue, negative: isNegative != other.isNegative)
    }

    private static func common(_ left: Int, _ right: Int) -> Int {
        guard right != 0 else { return left }
        return common(right, left % right)
    }

    public func scaled(by value: Rational) throws(Rational.Error) -> Self {
        Self(
            positive: try radicand * value.absolute.raised(to: degree),
            degree: degree,
            negative: isNegative != value.numerator.isNegative
        )
    }

    public var approximation: Double {
        let value = Self.root(radicand.approximation, degree: degree)
        return isNegative ? -value : value
    }

    public static func root<Degree: BinaryInteger>(_ value: Double, degree: Degree) -> Double {
        guard degree > 0 else { return degree == 0 ? .nan : 1 / root(value, degree: degree.magnitude) }
        if value < 0 { return degree & 1 == 0 ? .nan : -root(-value, degree: degree) }
        if value == 0 || value == 1 || !value.isFinite { return value }
        guard let degree = UInt(exactly: degree) else { return 1 }
        if degree == 1 { return value }
        var low = min(1, value)
        var high = max(1, value)
        var middle = low + (high - low) / 2
        while middle != low, middle != high {
            var power = degree
            var factor = middle
            var product = 1.0
            while power != 0 {
                if power & 1 != 0 { product *= factor }
                power >>= 1
                if power != 0 { factor *= factor }
            }
            if product == value { return middle }
            if product < value { low = middle } else { high = middle }
            middle = low + (high - low) / 2
        }
        return middle
    }
}
