// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KTVHTTPCache",
    platforms: [
        .iOS(.v17),
        .tvOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "KTVHTTPCache",
            targets: ["KTVHTTPCache"]
        ),
        .library(
            name: "KTVHTTPCacheSwift",
            targets: ["KTVHTTPCacheSwift"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/robbiehanson/CocoaAsyncSocket.git",
            from: "7.6.5"
        ),
    ],
    targets: [
        .target(
            name: "KTVHTTPCache",
            dependencies: [
                .product(name: "CocoaAsyncSocket", package: "CocoaAsyncSocket"),
            ],
            path: "KTVHTTPCache",
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("."),
                .headerSearchPath("Classes/KTVHCCommon"),
                .headerSearchPath("Classes/KTVHCDataStorage"),
                .headerSearchPath("Classes/KTVHCDownload"),
                .headerSearchPath("Classes/KTVHCHTTPServer"),
                .headerSearchPath("Classes/KTVHCTools"),
                .headerSearchPath("CocoaHTTPServer"),
                .headerSearchPath("CocoaHTTPServer/Categories"),
                .headerSearchPath("CocoaHTTPServer/Responses"),
                .headerSearchPath("CocoaHTTPServer/Mime"),
            ]
        ),
        .target(
            name: "KTVHTTPCacheSwift",
            dependencies: ["KTVHTTPCache"],
            path: "Sources/KTVHTTPCacheSwift"
        ),
    ]
)
