// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TripTailor",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "TripTailor",
            targets: ["TripTailor"])
    ],
    dependencies: [
        .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "10.20.0"),
        .package(url: "https://github.com/googlemaps/ios-maps-sdk", from: "8.3.0"),
        .package(url: "https://github.com/RevenueCat/purchases-ios.git", from: "4.31.0"),
    ],
    targets: [
        .target(
            name: "TripTailor",
            dependencies: [
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseStorage", package: "firebase-ios-sdk"),
                .product(name: "FirebaseMessaging", package: "firebase-ios-sdk"),
                .product(name: "GoogleMaps", package: "ios-maps-sdk"),
                .product(name: "GooglePlaces", package: "ios-maps-sdk"),
                .product(name: "RevenueCat", package: "purchases-ios"),
            ]
        )
    ]
)
