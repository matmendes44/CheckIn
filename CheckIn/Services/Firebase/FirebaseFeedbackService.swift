import Foundation
import FirebaseFirestore

final class FirebaseFeedbackService: FeedbackService {
    private let db = Firestore.firestore()
    private let moderation: ModerationService

    init(moderation: ModerationService) {
        self.moderation = moderation
    }

    // Soon to be implemented 
    func submit(courseID: String, category: FeedbackCategory, comment: String) async throws {
        throw ServiceError.notImplemented
    }
    func feedback(for courseID: String) async throws -> [Feedback] { [] }
    func toggleUpvote(feedbackID: String) async throws { throw ServiceError.notImplemented }
    func reply(feedbackID: String, text: String) async throws { throw ServiceError.notImplemented }
    func setStatus(feedbackID: String, status: FeedbackStatus) async throws { throw ServiceError.notImplemented }
    func delete(feedbackID: String) async throws { throw ServiceError.notImplemented }
}
