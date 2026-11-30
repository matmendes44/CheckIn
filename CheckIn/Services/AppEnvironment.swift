//
//  AppEnvironment.swift
//  CheckIn
//

import Foundation
internal import Combine
// App environment (Source of truth for session + services)

@MainActor
final class AppEnvironment: ObservableObject {
    @Published private(set) var currentUser: User?
    @Published private(set) var isRestoring = true

    // Views only ever see the protocol types.
    let auth: AuthService
    let courses: CourseService
    let feedback: FeedbackService
    let checkIns: CheckInService
    let moderation: ModerationService

    /// Must be created after FirebaseApp.configure() (CheckInApp.init does this).
    init() {
        let moderation = LocalModerationService()
        self.moderation = moderation
        auth = FirebaseAuthService()
        courses = FirebaseCourseService()
        feedback = FirebaseFeedbackService(moderation: moderation)
        checkIns = FirebaseCheckInService()
    }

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

    /// Non-throwing so views can call it from a plain Button action.
    func signOut() {
        do { try auth.signOut() }
        catch { print("Sign out failed: \(error.localizedDescription)") }
        currentUser = nil
    }
}

// Moderation (local for now)

struct LocalModerationService: ModerationService {
    // Replace later.
    private let blocked = ["idiot", "stupid", "hate you", "kill"]

    func validate(_ text: String) -> ModerationResult {
        let lower = text.lowercased()
        if blocked.contains(where: lower.contains) {
            return .flagged(reason: "Please keep feedback respectful and constructive.")
        }
        return .approved
    }
}

// Student home view model

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var courses: [Course] = []
    @Published var errorMessage: String?

    private let service: CourseService
    private let user: User

    init(service: CourseService, user: User) {
        self.service = service
        self.user = user
    }

    func load() async {
        do { courses = try await service.courses(for: user) }
        catch { errorMessage = error.localizedDescription }
    }

    @discardableResult
    func join(code: String) async -> Bool {
        errorMessage = nil
        do {
            _ = try await service.joinCourse(code: code)
            await load()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
