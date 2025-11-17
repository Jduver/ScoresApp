//
//  ScoresVM.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 10/11/25.
//

import SwiftUI
import Combine

enum Ordenacion: String, Identifiable, CaseIterable {
    case none = "Ninguna"
    case ascended = "Ascendente"
    case descended = "Descendente"
    
    var id: Self { self }
}

final class ScoresVM: ObservableObject {
    @Published var scores: [Score] {
        didSet {
            try? repository.saveScores(scores)
        }
    }
    private let repository: DataRepository
    
    @Published var search = ""
    
    @Published var showAlert = false
    @Published var msg = ""
    
    @Published var orden: Ordenacion = .none
    
    private var scoreToDelete: Score?
    
    var scoresFiltered: [Score] {
        scores.filter {
            search.isEmpty || $0.title.range(of: search, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }
    
    var composerNames: [String] {
        Set(scores.map(\.composer)).sorted()
    }

    var composers: [Composer] {
        Set(scores.map(\.composer)).sorted().map { composer in
            Composer(composer: composer,
                     scores: scores.filter { $0.composer == composer }
                                    .filter {
                                        search.isEmpty || $0.title.range(of: search,
                                                                         options: [.caseInsensitive, .diacriticInsensitive]) != nil
                                    }
                                    .sorted {
                                        switch orden {
                                        case .none:
                                            $0.id < $1.id
                                        case .ascended:
                                            $0.title < $1.title
                                        case .descended:
                                            $0.title > $1.title
                                        }
                                    }
            )
        }
    }

    var scoresByComposer: [[Score]] {
        Dictionary(grouping: scores) { score in
            score.composer
        }.values.sorted { s1, s2 in
            s1.first?.composer ?? "" <= s2.first?.composer ?? ""
        }
    }
    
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
    
    func deleteRow(composer: String, indexset: IndexSet) {
        if let index = indexset.first,
           let scoresComposer = composers.first(where: { $0.composer == composer })?.scores {
            let score = scoresComposer[index]
            msg = "¿Seguro que quieres borrar el score de \(score.title)?"
            showAlert.toggle()
            scoreToDelete = score
        }
    }
    
    func deletePendingScore() {
        if let scoreToDelete {
            scores.removeAll(where: { $0.id == scoreToDelete.id })
        }
    }

    func insert(score: Score) {
        scores.append(score)
    }

    func generateNewID() -> Int {
        (scores.map(\.id).max() ?? 0) + 1
    }
    
    func update(score: Score) {
        if let index = scores.firstIndex(where: { $0.id == score.id }) {
            scores[index] = score
        }
    }
}

