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
        Form {
            Section("Información") {
                LabeledContent("Título", value: score.title)
                LabeledContent("Compositor", value: score.composer)
                LabeledContent("Año", value: score.yearS)
                LabeledContent("Duración", value: score.lengthS)
            }

            Section("Portada") {
                HStack {
                    Spacer()
                    Image(score.cover)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 250, maxHeight: 250)
                        .cornerRadius(12)
                    Spacer()
                }
            }

            Section("Tracks") {
                ForEach(Array(score.tracks.enumerated()), id: \.offset) { index, track in
                    Text("\(index + 1). \(track)")
                }
            }
        }
        .navigationTitle(score.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ScoreDetailView(score: .test)
    }
}
