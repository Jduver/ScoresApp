//
//  AddScoreView.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 11/11/25.
//

import SwiftUI
import PhotosUI

struct AddScoreView: View {
    @EnvironmentObject private var scoresVM: ScoresVM
    @ObservedObject private var addScoreVM = AddScoreViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                // MARK: - Información Básica
                Section("Información Básica") {
                    TextField("Título", text: $addScoreVM.title)
                        .textInputAutocapitalization(.words)

                    Picker("Compositor", selection: $addScoreVM.selectedComposer) {
                        ForEach(scoresVM.composerNames, id: \.self) { composer in
                            Text(composer).tag(composer)
                        }
                    }
                }

                // MARK: - Detalles
                Section("Detalles") {
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Año")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("Año", value: $addScoreVM.year, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.numberPad)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Duración (min)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("Duración", value: $addScoreVM.length, format: .number.precision(.fractionLength(1)))
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.decimalPad)
                        }
                    }
                }

                // MARK: - Carátula
                Section("Carátula") {
                    VStack(spacing: 12) {
                        if let coverImage = addScoreVM.coverImage {
                            Image(uiImage: coverImage)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 200)
                                .cornerRadius(12)
                        } else {
                            Image(systemName: "photo")
                                .font(.system(size: 60))
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, minHeight: 120)
                        }

                        PhotosPicker(selection: $addScoreVM.selectedPhotoItem,
                                     matching: .images) {
                            Label("Elegir carátula", systemImage: "photo.badge.plus")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .onChange(of: addScoreVM.selectedPhotoItem) { _, _ in
                            Task {
                                await addScoreVM.loadImage()
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                // MARK: - Tracks
                Section {
                    ForEach(addScoreVM.tracks.indices, id: \.self) { index in
                        HStack {
                            TextField("Track \(index + 1)", text: $addScoreVM.tracks[index])

                            if addScoreVM.tracks.count > 1 {
                                Button(role: .destructive) {
                                    addScoreVM.removeTrack(at: index)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Button {
                        addScoreVM.addTrack()
                    } label: {
                        Label("Añadir Track", systemImage: "plus.circle.fill")
                    }
                } header: {
                    Text("Tracks")
                }
            }
            .navigationTitle("Nuevo Score")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) {
                        dismiss()
                    } label: {
                        Label("Cancelar", systemImage: "xmark")
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    if #available(iOS 26, *) {
                        Button(role: .confirm) {
                            saveScore()
                        } label: {
                            Label("Guardar", systemImage: "checkmark")
                        }
                    } else {
                        Button {
                            saveScore()
                        } label: {
                            Label("Guardar", systemImage: "checkmark")
                        }
                    }
                }
            }
            .alert("Error de validación",
                   isPresented: $addScoreVM.showValidationAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(addScoreVM.validationMessage)
            }
        }
    }

    // MARK: - Actions
    private func saveScore() {
        let newID = scoresVM.generateNewID()

        if let newScore = addScoreVM.createScore(withID: newID) {
            scoresVM.insert(score: newScore)
            dismiss()
        }
    }
}

#Preview {
    AddScoreView()
        .environmentObject(ScoresVM(repository: RepositoryTest()))
}
