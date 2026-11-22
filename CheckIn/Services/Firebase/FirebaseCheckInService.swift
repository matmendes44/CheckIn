//
//  FirebaseCheckInService.swift
//  CheckIn
//
//  Created by Matheus Mendes on 11/11/26.
//



import Foundation
import FirebaseFirestore

final class FirebaseCheckInService: CheckInService {
    private let db = Firestore.firestore()

    func create(courseID: String) async throws -> CheckIn {
        throw ServiceError.notImplemented
    }

    func pendingCheckIn(for courseID: String) async throws -> CheckIn? {
        throw ServiceError.notImplemented
    }

    func respond(courseID: String, checkInID: String, rating: Int) async throws {
        throw ServiceError.notImplemented
    }

    func trend(for courseID: String) async throws -> [RatingTrendPoint] {
        throw ServiceError.notImplemented
    }
}
