//
//  ContentView.swift
//  CheckIn
//
// View for thread display and interaction in the CheckIn app.
// View section created by Aniyah Davis


import SwiftUI
import Foundation
import AuthenticationServices
extension Color {


    static let brandPlum   = Color(red: 0.36, green: 0.13, blue: 0.43) 
    static let brandPurple = Color(red: 0.30, green: 0.15, blue: 0.51)
    static let brandBlue   = Color(red: 0.14, green: 0.30, blue: 0.62)
    static let brandAccent = Color(red: 0.42, green: 0.24, blue: 0.68) 
    static let grad = Color(red: 0.4, green: 0.2, blue: 0.9) 
    static let accentColor = Color(red: 0.2, green: 0, blue: 0.7)

}

struct AppBackground: View {
    var body: some View {
        LinearGradient(
               colors: [.brandPlum, .brandPurple, .brandBlue],
               startPoint: .topLeading,
               endPoint: .bottomTrailing
           )
            .ignoresSafeArea()
    }
}

struct ContentView: View {
    @EnvironmentObject var env: AppEnvironment
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            
            ZStack {
                AppBackground()
                if env.isRestoring {
                    ProgressView().tint(.white).controlSize(.large)
                } else if let user = env.currentUser {
                    switch user.role {
                    case .professor:
                        ProfessorHomeView(service: env.courses, user: user).id(user.id)
                    case .student:
                        StudentHomeView(service: env.courses, user: user).id(user.id)
                    }
                } else {
                    ScrollView { LoginPage() }
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Button("CheckIn") { path = NavigationPath() }
                        .font(.title)
                        .foregroundStyle(.white)
                }
            }
            .navigationDestination(for: Course.self) { course in
                if let user = env.currentUser {
                    CourseDetailView(courseID: course.id, courseName: course.name,
                                     professorName: course.professorName, user: user,
                                     feedback: env.feedback, checkIns: env.checkIns)
                }
            }
        }
        
        .onChange(of: env.currentUser?.id) { _, _ in
            path = NavigationPath()
        }
    }
}
