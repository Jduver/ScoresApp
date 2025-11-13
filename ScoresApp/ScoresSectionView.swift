//
//  ScoresSectionView.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 12/11/25.
//

import SwiftUI

struct ScoresSectionView: View {
    @ObservedObject var vm = ScoresVM()
    
    @State private var showInsert = false
    @State private var detents: PresentationDetent = .medium
    @State private var searchPresent = false
    
    var body: some View {
        NavigationStack {
            list2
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
    
    var list1: some View {
        List {
            ForEach(vm.scoresByComposer, id: \.self) { scores in
                Section {
                    ForEach(scores) { score in
                        ScoreRow(score: score)
                    }
                } header: {
                    Text(scores.first?.composer ?? "")
                }
            }
            .onDelete(perform: vm.delete)
        }
    }

    var list2: some View {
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
    }
    
    var list3: some View {
        ScrollView {
            LazyVStack(pinnedViews: [.sectionHeaders]) {
                ForEach(vm.composers) { composer in
                    if !composer.scores.isEmpty {
                        Section {
                            ForEach(composer.scores) { score in
                                ScoreRow2(score: score)
                                    .swipeActions(edge: .leading) {
                                        Button {
                                            
                                        } label: {
                                            Image(systemName: "star")
                                        }
                                        .tint(.yellow)
                                    }
                            }
                        } header: {
                            ComposerHeader(composer: composer.composer)
                        }
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        .safeAreaPadding()
    }
    
    var list4: some View {
        ScrollView {
            LazyVStack(pinnedViews: [.sectionHeaders]) {
                ForEach(vm.scores) { score in
                    ScoreRow2(score: score)
                        .contextMenu {
                            Button {
                                
                            } label: {
                                Label("Favorito", systemImage: "star")
                            }
                            .tint(.yellow)
                            Button(role: .destructive) {
                                
                            } label: {
                                Label("Borrar", systemImage: "trash")
                            }
                        }
                }
                .onDelete(perform: vm.delete)
            }
        }
        .scrollIndicators(.hidden)
        .safeAreaPadding()
    }
}

#Preview {
    ScoresSectionView(vm: ScoresVM(repository: RepositoryTest()))
}
