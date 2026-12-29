# radical

Use this package when a computation takes roots or fractional powers of exact rationals and must keep irrational results exact, such as √2 or ∛5, instead of rounding them to Double.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/radical", branch: "main")`
- `.product(name: "Radical", package: "radical")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Radical` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Radical

- `Radical` (struct)
