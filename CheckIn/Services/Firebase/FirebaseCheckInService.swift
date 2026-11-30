import Foundation
import FirebaseAuth
import FirebaseFirestore

final class FirebaseCheckInService: CheckInService {
    private let db = Firestore.firestore()

    private func checkInsCol(_ courseID: String) -> CollectionReference {
        db.collection("courses").document(courseID).collection("checkIns")
    }

    // Professor creates a checkin and students in the course gets prompted
    func create(courseID: String) async throws -> CheckIn {
        guard Auth.auth().currentUser != nil else { throw ServiceError.notSignedIn }
        let ref = checkInsCol(courseID).document()
        let checkIn = CheckIn(id: ref.documentID, courseID: courseID, createdAt: Date())
        try await ref.setData(Firestore.Encoder().encode(checkIn))
        return checkIn
    }

    // Shows the newest check-in if this student has not answered it yet
    func pendingCheckIn(for courseID: String) async throws -> CheckIn? {
        guard let uid = Auth.auth().currentUser?.uid else { throw ServiceError.notSignedIn }
        let snap = try await checkInsCol(courseID)
            .order(by: "createdAt", descending: true)
            .limit(to: 1)
            .getDocuments()
        guard let doc = snap.documents.first else { return nil }

        let answered = try await doc.reference.collection("receipts").document(uid).getDocument().exists
        if answered { return nil }
        return try doc.data(as: CheckIn.self)
    }

    // Anonymous rating + the student receipt of the checkin
    func respond(courseID: String, checkInID: String, rating: Int) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { throw ServiceError.notSignedIn }
        guard (1...5).contains(rating) else { throw ServiceError.invalidInput("Pick 1 to 5 stars.") }

        let responseRef = db.collection("checkInResponses").document()
        let receiptRef = checkInsCol(courseID).document(checkInID)
            .collection("receipts").document(uid)
        let response = CheckInResponse(id: responseRef.documentID, courseID: courseID,
                                       checkInID: checkInID, rating: rating, submittedAt: Date())

        let batch = db.batch()
        batch.setData(try Firestore.Encoder().encode(response), forDocument: responseRef)
        batch.setData([:], forDocument: receiptRef)      // empty on purpose: no rating, no link
        try await batch.commit()
    }

    // Professor: one point per checkin that has responses. oldest goes first
    func trend(for courseID: String) async throws -> [RatingTrendPoint] {
        let checkIns = try await checkInsCol(courseID)
            .order(by: "createdAt")
            .getDocuments()
            .documents.map { try $0.data(as: CheckIn.self) }

        let responses = try await db.collection("checkInResponses")
            .whereField("courseID", isEqualTo: courseID)
            .getDocuments()
            .documents.map { try $0.data(as: CheckInResponse.self) }

        let byCheckIn = Dictionary(grouping: responses, by: \.checkInID)
        return checkIns.compactMap { checkIn in
            guard let ratings = byCheckIn[checkIn.id], !ratings.isEmpty else { return nil }
            let average = Double(ratings.map(\.rating).reduce(0, +)) / Double(ratings.count)
            return RatingTrendPoint(date: checkIn.createdAt, average: average)
        }
    }
}
