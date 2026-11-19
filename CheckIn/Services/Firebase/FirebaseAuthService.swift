//
//  FirebaseAuthService.swift
//  CheckIn
//
//  Created by Matheus Mendes on 11/11/26.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

final class FirebaseAuthService: AuthService {
    private let db = Firestore.firestore()
    private(set) var currentUser: User?

    func restoreSession() async -> User? {
        guard let uid = Auth.auth().currentUser?.uid else { return nil }
        currentUser = try? await loadProfile(uid: uid)
        return currentUser
    }

    func signUp(name: String, email: String, password: String, role: UserRole) async throws -> User {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        let user = User(id: result.user.uid, name: name, role: role)
        try db.collection("users").document(user.id).setData(from: user)
        currentUser = user
        return user
    }

    func signIn(email: String, password: String) async throws -> User {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        let user = try await loadProfile(uid: result.user.uid)
        currentUser = user
        return user
    }

    func signOut() throws {
        try Auth.auth().signOut()
        currentUser = nil
    }

    private func loadProfile(uid: String) async throws -> User {
        let snap = try await db.collection("users").document(uid).getDocument()
        guard snap.exists else { throw ServiceError.notFound }
        return try snap.data(as: User.self)
    }
}
