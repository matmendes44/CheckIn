//  Entities.swift
//  CheckIn
//
//  Created by Matheus Mendes on 10/23/26.
//
import Foundation

enum UserRole: String, Codable {
    case student
    case professor
}

enum FeedbackCategory: String, Codable, CaseIterable {
    case pace, clarity, volume, examples, materials, assignments
}

enum FeedbackStatus: String, Codable, CaseIterable {
    case open, acknowledged, inProgress, done
}

///The user who is logged in. Role defines if they are student or professor.
struct User: Identifiable, Codable {
    let id: String
    var name: String
    var role: UserRole
    var email: String? = nil
}

///This is an active course.
/// - Join code allows students to enroll.
/// - Professor ID links the course to the professor.
struct Course: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var joinCode: String
    var professorID: String
    var professorName: String = ""
}

///The anonymous feedback.
/// - Feedback Category, courseID, createdAt, and ID never change so they're let
struct Feedback: Identifiable, Codable {
    //No User name to ID post for anonimity
    let id: String
    let courseID: String
    var category: FeedbackCategory
    var comment: String
    var upvoteCount: Int
    var status: FeedbackStatus
    var professorReply: String?
    let createdAt: Date
}

/// Created by the professor; every student in the course is prompted to rate it.
struct CheckIn: Identifiable, Codable {
    let id: String
    let courseID: String
    let createdAt: Date
}

/// A student's anonymous answer to a CheckIn. No user ID, for anonymity.
struct CheckInResponse: Identifiable, Codable {
    let id: String
    let courseID: String
    let checkInID: String
    let rating: Int        // 1...5
    let submittedAt: Date
}

struct CategorySummary { let category: FeedbackCategory; let items: [Feedback]}

struct RatingTrendPoint { let date: Date; let average: Double}
