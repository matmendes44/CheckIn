//
//  
//
//
//
//

import Foundation

enum ServiceError: LocalizedError {
    case notSignedIn, notFound, notEnrolled, permissionDenied, notImplemented
    case invalidInput(String)
    case rejected(String)

    var errorDescription: String? {
        switch self {
        case .notSignedIn: "You need to sign in."
        case .notFound: "Not found."
        case .notEnrolled: "You're not enrolled in this course."
        case .permissionDenied: "You don't have permission to do that."
        case .notImplemented: "Not implemented yet."
        case .invalidInput(let why): why
        case .rejected(let why): why
        }
    }
}
