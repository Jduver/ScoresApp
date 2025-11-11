//
//  ScoresVM.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 10/11/25.
//

import SwiftUI
import Combine

final class ScoresVM: ObservableObject {
    @Published var scores: [Score]
    private let repository: DataRepository
    
    init(repository: DataRepository = Repository()) {
        self.repository = repository
        do {
            self.scores = try repository.loadScores()
        } catch {
            self.scores = []
            print(error)
        }
    }
    
    func delete(indexset: IndexSet) {
        scores.remove(atOffsets: indexset)
    }
}

