//
//  ContentView.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 10/11/25.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var vm = ScoresVM()
    
    @State private var showInsert = false
    @State private var detents: PresentationDetent = .medium
    @State private var searchPresent = false
    
    var body: some View {
        NavigationStack {
            VStack {
                List {
                    ForEach(vm.scoresFiltered) { score in
                        ScoreRow(score: score)
                    }
                    .onDelete(perform: vm.delete)
                }
            }
            .listStyle(.grouped)
            .navigationTitle("Scores")
            .searchable(text: $vm.search,
                        isPresented: $searchPresent,
                        prompt: Text("Introduzca el título a buscar"))
            .toolbarButton {
                showInsert.toggle()
            } label: {
                Label("Insertar", systemImage: "plus")
            }
            .sheet(isPresented: $showInsert) {
                AddScoreView()
                    .presentationDetents([.medium, .large],
                                         selection: $detents)
                    .presentationDragIndicator(.visible)
                    .presentationBackgroundInteraction(.enabled)
            }
        }
    }
}

#Preview {
    ContentView(vm: ScoresVM(repository: RepositoryTest()))
}
