//
//  Repository.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 10/11/25.
//

import Foundation

protocol DataRepository: JSONLoader {
    func load() throws -> [Score]
    func save(scores: [Score]) throws
}

extension DataRepository {
    func load() throws -> [Score] {
        try load(type: [Score].self)
    }
    
    func save(scores: [Score]) throws {
        try save(data: scores)
    }
}

