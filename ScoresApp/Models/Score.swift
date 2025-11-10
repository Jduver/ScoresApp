//
//  Score.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 10/11/25.
//

import Foundation


struct Score: Codable, Identifiable {
    let id: Int
    let title: String
    let composer: String
    let year: Int
    let length: Double
    let cover: String
    let tracks: [String]
}



// ALMENDRUCO'S TRICK SI HUBIERA IDS DUPLICADOS DE NUESTROS QUERIDOS COMPAÑEROS DE LA API
//struct Score: Codable {
//    let id = UUID()
//    let idMaldito: Int
//    let title: String
//    let composer: String
//    let year: Int
//    let length: Double
//    let cover: String
//    let tracks: [String]
//    
//    enum CodingKeys: String, CodingKey {
//        case title, composer, year, length, cover, tracks
//        case idMaldito = "id"
//    }
//}
