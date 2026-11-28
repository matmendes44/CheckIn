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
        guard !trimmed.isEmpty else {throw ServiceError.invalidInput("Name can't be empty")}
        
        //Auto Generated ID
        let courseRef = db.collection("courses").document()
        
        
        for _ in 0..<5 {
            let code = Self.makeJoinCode()
            let course = Course(id: courseRef.documentID, name: trimmed, joinCode: code, professorID: uid)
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
        throw ServiceError.notImplemented
    }
    
    //
    func courses(for user: User) async throws -> [Course] {
        throw ServiceError.notImplemented
    }
    
    // Makes the codes easy to read.
    private static let codeAlphabet = Array("ABCDEFGHJKMNPQRSTUVWXYZ23456789")
    
    // Join Code Creation
    static func makeJoinCode(length: Int = 6) -> String {
        String((0..<length).map { _ in codeAlphabet.randomElement()! })
    }
    
}
