//
//  ScoreDetailView.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 12/11/25.
//

import SwiftUI

struct ScoreDetailView: View {
    let score: Score
    
    var body: some View {
        Text(score.title)
    }
}

#Preview {
    ScoreDetailView(score: .test)
}
