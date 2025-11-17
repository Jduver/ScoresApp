//
//  ScoreRow.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 11/11/25.
//

import SwiftUI

struct ScoreRow: View {
    let score: Score
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(score.title)
                    .font(.headline)
                    .accessibilityLabel("Title: \(score.title)")
                Text(score.composer)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Composer: \(score.composer)")
                HStack {
                    Text(score.yearS)
                        .accessibilityLabel("Year: \(score.yearS)")
                    Spacer()
                    Text(score.lengthS)
                        .accessibilityLabel("Length: \(score.lengthS)")
                }
                .font(.caption)
                .padding(.vertical, 2)
            }
            
            Image(decorative: score.cover)
                .resizable()
                .scaledToFit()
                .frame(width: 100)
                .clipShape(.rect(cornerRadius: 11))
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ScoreRow(score: .test)
}
