//
//  Repository.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 10/11/25.
//

import Foundation

struct Repository: DataRepository {
    var url: URL {
        Bundle.main.url(forResource: "scoresdata", withExtension: "json")!
    }
}

struct RepositoryTest: DataRepository {
    var url: URL {
        Bundle.main.url(forResource: "scoresdatatest", withExtension: "json")!
    }
    
    func save(scores: [Score]) throws {
        print("Se han intentado guardar \(scores.count).")
    }
}
