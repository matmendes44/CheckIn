import Foundation
import Observation

@MainActor @Observable
final class AppServices {
    static let shared = AppServices()   // first accessed after FirebaseApp.configure(), so this is safe

    let auth: AuthService = FirebaseAuthService()
    //let courses: CourseService = FirebaseCourseService()
    //let feedback: FeedbackService = FirebaseFeedbackService()
    //let checkIns: CheckInService = FirebaseCheckInService()
    //let moderation: ModerationService = LocalModerationService()

    private(set) var currentUser: User?
    private(set) var isRestoring = true

    func restoreSession() async {
        currentUser = await auth.restoreSession()
        isRestoring = false
    }

    func signIn(email: String, password: String) async throws {
        currentUser = try await auth.signIn(email: email, password: password)
    }
    
    func signUp(name: String, email: String, password: String, role: UserRole) async throws {
        currentUser = try await auth.signUp(name: name, email: email, password: password, role: role)
    }

    func signOut() throws {
        try auth.signOut()
        currentUser = nil
    }
}
