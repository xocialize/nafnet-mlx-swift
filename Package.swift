// swift-tools-version: 6.0
import PackageDescription

// nafnet-mlx-swift — Swift/MLX NAFNet image restoration (denoise / deblock) for Apple Silicon.
// Companion to the Python reference `xocialize/nafnet-mlx`. Extracted from
// forge-studio-optimizer's Restoration (ADR-0003/0010: width=24 signage-trained default;
// parity fp32 ~2e-6 / fp16 3.35e-3 on real weights). Public width64 checkpoints
// (mlx-community/NAFNet-{SIDD,GoPro,REDS}-width64) load via explicit init args.
let package = Package(
    name: "nafnet-mlx-swift",
    platforms: [.macOS(.v15)],
    products: [
        .library(name: "NAFNetMLX", targets: ["NAFNetMLX"]),
    ],
    dependencies: [
        .package(url: "https://github.com/ml-explore/mlx-swift", from: "0.30.0"),
    ],
    targets: [
        .target(
            name: "NAFNetMLX",
            dependencies: [
                .product(name: "MLX", package: "mlx-swift"),
                .product(name: "MLXFast", package: "mlx-swift"),
                .product(name: "MLXNN", package: "mlx-swift"),
            ],
            // Per-file .copy so the bundle layout is flat (forge ADR-0011).
            resources: [
                .copy("Resources/nafnet.safetensors"),
            ]
        ),
        .testTarget(
            name: "NAFNetMLXTests",
            dependencies: [
                "NAFNetMLX",
                .product(name: "MLX", package: "mlx-swift"),
                .product(name: "MLXNN", package: "mlx-swift"),
            ]
        ),
    ]
)
