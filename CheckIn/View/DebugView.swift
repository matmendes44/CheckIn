//
//  DebugView.swift
//  CheckIn
//
//  Temporary screen for the Firebase services while the
//  database is built. Remove before merging with main.
//

import SwiftUI

struct DebugView: View {
    private let services = AppServices.shared
    
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var role: UserRole = .student
    @State private var errorMessage: String?
    @State private var courseName = ""
    @State private var lastResult: String?
    @State private var joinCode = ""
    @State private var myCourses: [Course] = []
    
    var body: some View {
        
        if services.isRestoring{
            ProgressView()
        } else if let user = services.currentUser {
            
            VStack {
                Text("Signed in as \(user.name) (\(user.role.rawValue))")
                Text(user.id).font(.caption).foregroundStyle(.secondary)
                Button("Sign out") {
                    run {
                        try services.signOut()
                        myCourses = []
                        lastResult = nil
                    }
                }
                
                if user.role == .professor {
                    TextField("Course name", text: $courseName)
                        .textFieldStyle(.roundedBorder)
                    Button("Create course") {
                        run {
                            let course = try await services.courses.createCourse(name: courseName)
                            lastResult = "Created \(course.name), code \(course.joinCode)"
                        }
                    }
                }
                
                if user.role == .student {
                    TextField("Join code", text: $joinCode)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.characters)
                    Button("Join course") {
                        run {
                            let course = try await services.courses.joinCourse(code: joinCode)
                            lastResult = "Joined \(course.name)"
                        }
                    }
                }

                Button("Load my courses") {
                    run { myCourses = try await services.courses.courses(for: user) }
                }
                ForEach(myCourses) { course in
                    Text("\(course.name) · \(course.joinCode)")
                }
                
                if let lastResult { Text(lastResult) }
                if let errorMessage { Text(errorMessage).foregroundStyle(.red) }
            }
            
        } else {
            Form {
                Section("Account") {
                    
                    TextField("Name (sign up only)", text: $name)
                    TextField("Email", text: $email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                    SecureField("Password (6+ characters)", text: $password)
                    Picker("Role (sign up only)", selection: $role) {
                        Text("Student").tag(UserRole.student)
                        Text("Professor").tag(UserRole.professor)
                    }
                }
                
                Section {
                    
                    Button("Sign Up") {
                        run {try await services.signUp(name: name, email: email, password: password, role: role)}
                    }
                    
                    Button("Sign In") {
                        run {try await services.signIn(email: email, password: password)}
                    }
                    
                    if let errorMessage {
                        Section{
                            Text(errorMessage).foregroundStyle(Color.red)
                        }
                    }
                    
                }
            }
        }
        
    }
    
    
    // Runs a service call and shows any errors instead of crashing.
    private func run(_ action: @escaping @MainActor () async throws -> Void) {
        errorMessage = nil
        Task {
            do { try await action() }
            catch { errorMessage = error.localizedDescription }
        }
    }
}
