//
//  FirebaseCourseService.swift
//  CheckIn
//
//  Created by Matheus Mendes on 11/11/26.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

final class FirebaseCourseService: CourseService {
    
    private let db = Firestore.firestore()
    
    
    ///Course Creation for professors
    func createCourse(name: String) async throws -> Course {
        guard let uid = Auth.auth().currentUser?.uid else {throw ServiceError.notSignedIn}
        
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        // Copy the professor's name onto the course so students see it without reading users/{uid}.
        let profile = try await db.collection("users").document(uid).getDocument()
        let professorName = profile.data()?["name"] as? String ?? ""
        
        //Auto Generated ID
        let courseRef = db.collection("courses").document()
        
        
        for _ in 0..<5 {
            let code = Self.makeJoinCode()
            let course = Course(id: courseRef.documentID, name: trimmed, joinCode: code, professorID: uid, professorName: professorName)
            let codeRef = db.collection("joinCodes").document(code)
            
            let created = try await db.runTransaction { transaction, errorPointer -> Any? in
                do {
                    if try transaction.getDocument(codeRef).exists {return false} //in case the cousre code is taken
                    try transaction.setData(from: course, forDocument: courseRef)
                    transaction.setData(["courseId": course.id], forDocument: codeRef)
                    return true
                } catch {
                    errorPointer?.pointee = error as NSError
                    return nil
                }
            }
            
            if created as? Bool == true { return course }
        }
        throw ServiceError.invalidInput("Failed to create course code. Try again.")
    }
    
    //Joining a course
    func joinCourse(code: String) async throws -> Course {
        guard let uid = Auth.auth().currentUser?.uid else { throw ServiceError.notSignedIn }

        let normalized = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard normalized.count == 6 else { throw ServiceError.invalidInput("Join Codes are 6 characters.") }

        // The course lookup this code belongs to.
        let codeSnap = try await db.collection("joinCodes").document(normalized).getDocument()
        guard let courseID = codeSnap.data()?["courseId"] as? String else {
            throw ServiceError.invalidInput("No course found with that code.")
        }

        // Enrollment. Unless already enrolled
        let courseRef = db.collection("courses").document(courseID)
        let memberRef = courseRef.collection("members").document(uid)
        if try await !memberRef.getDocument().exists {
            try await memberRef.setData([
                "uid": uid,
                "joinCode": normalized,               // Firebase rules check this against the course's code
                "joinedAt": FieldValue.serverTimestamp()
            ])
        }

        // Now that we're a member, the rules let us read the course.
        return try await courseRef.getDocument().data(as: Course.self)
    }
    
    //Listing courses a user has
    func courses(for user: User) async throws -> [Course] {
        switch user.role {
        case .professor:
            let snap = try await db.collection("courses")
                .whereField("professorID", isEqualTo: user.id)
                .getDocuments()
            return try snap.documents.map { try $0.data(as: Course.self) }.sorted { $0.name < $1.name }

        case .student:
            // Every members/{uid} doc for this student, across all courses.
            let memberships = try await db.collectionGroup("members")
                .whereField("uid", isEqualTo: user.id)
                .getDocuments()

            var result: [Course] = []
            for doc in memberships.documents {
                // members/{uid} → parent collection "members" → parent doc courses/{courseId}
                guard let courseRef = doc.reference.parent.parent else { continue }
                result.append(try await courseRef.getDocument().data(as: Course.self))
            }
            return result.sorted { $0.name < $1.name }
        }
    }
    
    // Makes the join codes easy to read.
    private static let codeAlphabet = Array("ABCDEFGHJKMNPQRSTUVWXYZ23456789")
    
    // Join Code Creation
    static func makeJoinCode(length: Int = 6) -> String {
        String((0..<length).map { _ in codeAlphabet.randomElement()! })
    }
    
}
