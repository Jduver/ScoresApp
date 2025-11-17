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
    
    var docURL: URL {
        URL.documentsDirectory.appending(path: "scoresdata.json")
    }
}

struct RepositoryTest: DataRepository {
    var docURL: URL {
        URL.documentsDirectory.appending(path: "scoresdatatest.json")
    }
    
    var url: URL {
        Bundle.main.url(forResource: "scoresdatatest", withExtension: "json")!
    }
    
    func save(scores: [Score]) throws {
        print("Se han intentado guardar \(scores.count).")
    }
}
