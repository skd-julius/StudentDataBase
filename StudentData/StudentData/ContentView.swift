//
//  ContentView.swift
//  StudentData
//
//  Created by David on 10/14/25.
//

/*
Student database:
Display a list of students with their name and average grade
Add new students
Navigate to Student Detail page/screen to view, edit the subject/grades.
Add/update grades for each student

Assumption:
// Available subjects
["Math", "Science", "English", "History"]


Requirements:
 - Implement proper MVVM pattern
 - Follow SOLID principles
 - Use dependency injection
 - Create reusable, testable components
 

Bonus Points:
Input validation (grade range 0-100)
Grade letter display (A, B, C, etc.)
Sorting students by name, grade.
 */

import SwiftUI

// MARK: - MODEL
struct SubjectGrade: Identifiable, Hashable {
    let id = UUID()
    var subject: String
    var score: Double
}

struct Student: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var subjects: [SubjectGrade]
    
    var averageScore: Double {
        subjects.map { $0.score }.reduce(0, +) / Double(subjects.count)
    }
}

protocol StudentRepositoryProtocol {
    func getAllStudents() -> [Student]
    func addStudent(_ student: Student)
    func updateStudent(_ student: Student)
}

final class StudentRepository: StudentRepositoryProtocol, ObservableObject {
    @Published private(set) var students: [Student]
    
    init() {
        let subjects = ["Math", "Science", "English", "History"]
        self.students = (1...5).map { i in
            Student(name: "Student \(i)", subjects: subjects.map { SubjectGrade(subject: $0, score: Double.random(in: 60...100)) })
        }
    }
    
    func getAllStudents() -> [Student] { students }
    func addStudent(_ student: Student) { students.append(student) }
    func updateStudent(_ student: Student) {
        //TODO: add a validator for score to be between 0-100
        if let index = students.firstIndex(where: { $0.id == student.id }) {
            students[index] = student
        }
    }
}

// ViewModel
final class StudentListViewModel: ObservableObject {
    @Published var students: [Student] = []
    private let repository: StudentRepositoryProtocol
    
    init(repository: StudentRepositoryProtocol) {
        self.repository = repository
        loadStudents()
    }
    
    func loadStudents() {
        students = repository.getAllStudents()
    }
    
    func addStudent(name: String) {
        let new = Student(name: name, subjects: ["Math","Science","English","History"].map {
            SubjectGrade(subject: $0, score: Double.random(in: 60...100))
        })
        repository.addStudent(new)
        loadStudents()
    }
    
    func updateStudent(_ student: Student) {
        repository.updateStudent(student)
        loadStudents()
    }
}

// Views
struct StudentListView: View {
    @StateObject var viewModel: StudentListViewModel
    @State private var newName = ""
    
    var body: some View {
        NavigationStack {
            HStack {
                TextField("New Student", text: $newName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Button("Add") {
                    guard !newName.isEmpty else { return }
                    viewModel.addStudent(name: newName)
                    newName = ""
                }
            }.padding(.horizontal)
            
            List {
                ForEach(viewModel.students) { student in
                    NavigationLink(destination: StudentDetailView(student: student, onSave: viewModel.updateStudent)) {
                        VStack(alignment: .leading) {
                            Text(student.name).font(.headline)
                            Text(String(format: "Average: %.1f", student.averageScore))
                                .font(.subheadline).foregroundColor(.gray)
                        }
                    }
                }
            }
            .navigationTitle("Students")
        }
    }
}

struct StudentDetailView: View {
    @State var student: Student
    let onSave: (Student) -> Void
    
    var body: some View {
        Form {
            Section(header: Text("Grades")) {
                ForEach($student.subjects) { $sub in
                    HStack {
                        Text(sub.subject)
                        Spacer()
                        TextField("Score", value: $sub.score, format: .number)
                            .keyboardType(.decimalPad)
                            .frame(width: 60)
                    }
                }
            }
            Section {
                Button("Save") { onSave(student) }
                    .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle(student.name)
    }
}


#Preview {
    StudentListView(viewModel: StudentListViewModel(repository: StudentRepository()))
}
