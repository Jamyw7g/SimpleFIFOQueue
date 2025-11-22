
import PackageDescription

let package = Package(
    name: "SimpleFIFOQueue",
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "SimpleFIFOQueue",
            targets: ["SimpleFIFOQueue"]
        ),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "SimpleFIFOQueue"
        ),
        .testTarget(
            name: "SimpleFIFOQueueTests",
            dependencies: ["SimpleFIFOQueue"]
        ),
    ]
)
