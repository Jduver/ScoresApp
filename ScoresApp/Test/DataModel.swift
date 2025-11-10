//
//  DataModel.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 10/11/25.
//

import SwiftUI
import Combine

class DataModel: ObservableObject {
    @Published var name = "Some Name"
    @Published var isEnabled = false
}


struct MyView: View {
    @ObservedObject private var model = DataModel()

    var body: some View {
        Text(model.name)
        MySubView(isEnabled: $model.isEnabled)
    }
}


struct MySubView: View {
    @Binding var isEnabled: Bool

    var body: some View {
        Toggle("Enabled", isOn: $isEnabled)
    }
}
