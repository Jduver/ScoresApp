//
//  ScoresListView.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 13/11/25.
//

import SwiftUI

struct ScoresListView: View {
    @ObservedObject var vm = ScoresVM()

    @State private var showInsert = false
    @State private var detents: PresentationDetent = .medium
    @State private var searchPresent = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.composers) { composer in
                    Section {
                        ForEach(composer.scores) { score in
                            NavigationLink(value: score) {
                                ScoreRow(score: score)
                            }
                        }
                        .onDelete { index in
                            vm.deleteRow(composer: composer.composer,
                                         indexset: index)
                        }
                        .swipeActions(edge: .leading) {
                            Button {

                            } label: {
                                Image(systemName: "star")
                            }
                            .tint(.yellow)
                        }
                    } header: {
                        Text(composer.composer)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        ForEach(Ordenacion.allCases) { orden in
                            Button {
                                vm.orden = orden
                            } label: {
                                HStack {
                                    Text(orden.rawValue)
                                    if vm.orden == orden {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        Label("Ordenar", systemImage: "square.stack.fill")
                    }
                }
            }
            .alert("Borrado de score",
                   isPresented: $vm.showAlert) {
                Button(role: .cancel) {} label: {
                    Text("Cancelar")
                }
                Button(role: .destructive) {
                    withAnimation {
                        vm.deletePendingScore()
                    }
                } label: {
                    Text("Borrar")
                }
            } message: {
                Text(vm.msg)
            }
            .navigationTitle("Scores")
            .searchable(text: $vm.search,
                        isPresented: $searchPresent,
                        prompt: Text("Introduzca el título a buscar"))
            .navigationDestination(for: Score.self) { score in
                ScoreDetailView(score: score)
            }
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
    ScoresListView(vm: ScoresVM(repository: RepositoryTest()))
}
