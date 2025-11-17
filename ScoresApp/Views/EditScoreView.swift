//
//  EditScoreView.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 17/11/25.
//

import SwiftUI

struct EditScoreView: View {
    @EnvironmentObject private var scoresVM: ScoresVM
    @ObservedObject var vm: EditScoreVM
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        Form {
            Section {
                BorderedTextField("Enter the title of the score",
                                  label: "Title of the score",
                                  text: $vm.title,
                                  lines: 2)

                Picker("Select a composer",
                       selection: $vm.composer) {
                    ForEach(scoresVM.composerNames, id: \.self) { composer in
                        Text(composer)
                    }
                }
                .pickerStyle(.menu)

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading) {
                        Text("Year of the score")
                            .font(.headline)
                        TextField("Enter the year of release",
                                  value: $vm.year,
                                  format: .number.precision(.integerLength(4...4)))
                    }
                    .layoutPriority(1)
                    VStack(alignment: .leading) {
                        Text("Length")
                            .font(.headline)
                        TextField("Enter the length of the score",
                                  value: $vm.length,
                                  format: .number.precision(.integerAndFractionLength(integerLimits: 0...3, fractionLimits: 0...1)))
                    }
                    .frame(minWidth: 100)
                }
                .textFieldStyle(.roundedBorder)
            } header: {
                Text("Score info")
            }
        }
        .confirmButton {
            if let score = vm.validate() {
                scoresVM.update(score: score)
                dismiss()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Validation error",
               isPresented: $vm.showAlert) {} message: {
            Text(vm.errorMsg)
        }
    }
}

#Preview {
    NavigationStack {
        EditScoreView(vm: EditScoreVM(score: .test))
            .environmentObject(ScoresVM(repository: RepositoryTest()))
    }
}

/*
 @State private var fecha = Date.now
 
 TextField("Enter the date (DD/MM/YYYY)",
           value: $fecha,
           format: .dateTime.day(.twoDigits).month(.twoDigits).year(.defaultDigits))
 */
