//
//  InsertButton.swift
//  ScoresApp
//
//  Created by Julio César Fernández Muñoz on 11/11/25.
//

import SwiftUI

fileprivate struct InsertButtonV1: ViewModifier {
    @Binding var showInsert: Bool
    
    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem {
                    Button {
                        showInsert.toggle()
                    } label: {
                        Image(systemName: "plus")
                            .rotationEffect(showInsert ? .degrees(45) : .zero)
                    }
                }
            }
    }
}

fileprivate struct InsertButtonV2: ViewModifier {
    let callback: () -> Void
    
    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem {
                    Button {
                        callback()
                    } label: {
                        Label("Insertar", systemImage: "plus")
                    }
                }
            }
    }
}

fileprivate struct ToolbarButton<ViewContent>: ViewModifier where ViewContent: View {
    let callback: () -> Void
    @ViewBuilder let label: () -> ViewContent
    
    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem {
                    Button {
                        callback()
                    } label: {
                        label()
                    }
                }
            }
    }
}

extension View {
    func insertButtonV1(show: Binding<Bool>) -> some View {
        modifier(InsertButtonV1(showInsert: show))
    }
    
    func insertButtonV2(callback: @escaping () -> Void) -> some View {
        modifier(InsertButtonV2(callback: callback))
    }
    
    func toolbarButton<ViewContent>(action: @escaping () -> Void,
                                    label: @escaping () -> ViewContent) -> some View where ViewContent: View {
        modifier(ToolbarButton(callback: action, label: label))
    }
}
