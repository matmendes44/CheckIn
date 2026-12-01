import Foundation
import FirebaseAuth
import FirebaseFirestore

final class FirebaseFeedbackService: FeedbackService {
    private let db = Firestore.firestore()
    private let moderation: ModerationService

    init(moderation: ModerationService) {
        self.moderation = moderation
    }

    private var feedbackCol: CollectionReference { db.collection("feedback") }

    /// Student posts anonymous feedback. No author is stored.
    func submit(courseID: String, category: FeedbackCategory, comment: String) async throws {
        guard Auth.auth().currentUser != nil else { throw ServiceError.notSignedIn }
        let text = try moderated(comment)

        let ref = feedbackCol.document()
        let item = Feedback(id: ref.documentID, courseID: courseID, category: category,
                            comment: text, upvoteCount: 0, status: .open,
                            professorReply: nil, createdAt: Date())
        // Encode then await, so errors (e.g. permission denied) actually reach the caller.
        try await ref.setData(Firestore.Encoder().encode(item))
    }

    /// Most-upvoted first, newest first on ties. Needs a composite index (part 2).
    func feedback(for courseID: String) async throws -> [Feedback] {
        let snap = try await feedbackCol
            .whereField("courseID", isEqualTo: courseID)
            .order(by: "upvoteCount", descending: true)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        return try snap.documents.map { try $0.data(as: Feedback.self) }
    }

    /// One upvote per user: the upvotes/{uid} doc and the ±1 change happen together or not at all.
    func toggleUpvote(feedbackID: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { throw ServiceError.notSignedIn }
        let ref = feedbackCol.document(feedbackID)
        let voteRef = ref.collection("upvotes").document(uid)

        _ = try await db.runTransaction { tx, errorPointer -> Any? in
            do {
                guard try tx.getDocument(ref).exists else { throw ServiceError.notFound }
                if try tx.getDocument(voteRef).exists {
                    tx.deleteDocument(voteRef)
                    tx.updateData(["upvoteCount": FieldValue.increment(Int64(-1))], forDocument: ref)
                } else {
                    tx.setData(["uid": uid], forDocument: voteRef)
                    tx.updateData(["upvoteCount": FieldValue.increment(Int64(1))], forDocument: ref)
                }
                return nil
            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
    }

    // Professor only. The rules reject anyone who is not this course's professor.

    func reply(feedbackID: String, text: String) async throws {
        let text = try moderated(text)
        try await feedbackCol.document(feedbackID).updateData(["professorReply": text])
    }

    func setStatus(feedbackID: String, status: FeedbackStatus) async throws {
        try await feedbackCol.document(feedbackID).updateData(["status": status.rawValue])
    }

    func delete(feedbackID: String) async throws {
        try await feedbackCol.document(feedbackID).delete()
    }

    // Helpers

    private func moderated(_ text: String) throws -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw ServiceError.invalidInput("Text can't be empty.") }
        if case .flagged(let reason) = moderation.validate(trimmed) {
            throw ServiceError.rejected(reason)
        }
        return trimmed
    }
}
