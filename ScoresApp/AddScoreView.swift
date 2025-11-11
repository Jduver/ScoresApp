//
//  AddScoreView.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 11/11/25.
//

import SwiftUI

struct AddScoreView: View {
    var body: some View {
        NavigationStack {
            Text("Hello, World!")
                .navigationTitle("Add score")
                .navigationBarTitleDisplayMode(.inline)
                .closeButton
        }
    }
}

#Preview {
    AddScoreView()
}
