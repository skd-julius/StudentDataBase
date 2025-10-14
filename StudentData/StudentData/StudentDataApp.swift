//
//  StudentDataApp.swift
//  StudentData
//
//  Created by David on 10/14/25.
//

import SwiftUI

@main
struct StudentDataApp: App {
    var body: some Scene {
        WindowGroup {
            StudentListView(viewModel: StudentListViewModel(repository: StudentRepository()))
        }
    }
}
