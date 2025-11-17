//
//  ScoresAppApp.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 10/11/25.
//

import SwiftUI

@main
struct ScoresAppApp: App {
    @StateObject private var vm = ScoresVM()
    
    var body: some Scene {
        WindowGroup {
            ScoresListView()
                .environmentObject(vm)
                .onAppear {
                    print(URL.documentsDirectory)
                }
        }
    }
}
