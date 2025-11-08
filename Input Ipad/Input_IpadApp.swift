// Input_IpadApp.swift
import SwiftUI
import PencilKit

@main
struct Input_IpadApp: App {
    @StateObject private var tools = ToolState()

    var body: some Scene {
        WindowGroup {
            DrawingView()
                .environmentObject(tools)
        }
        .commands {
            CommandMenu("Drawing Tools") {
                Button("Pen") { tools.currentTool = .pen }
                    .keyboardShortcut("1", modifiers: .command)
                Button("Marker") { tools.currentTool = .marker }
                    .keyboardShortcut("2", modifiers: .command)
                Button("Pencil") { tools.currentTool = .pencil }
                    .keyboardShortcut("3", modifiers: .command)
                Button("Eraser") { tools.currentTool = .eraser }
                    .keyboardShortcut("e", modifiers: .command)
                Divider()
                Button("Increase Thickness") { tools.bumpWidth(+2) }
                    .keyboardShortcut("+", modifiers: .command)
                Button("Decrease Thickness") { tools.bumpWidth(-2) }
                    .keyboardShortcut("-", modifiers: .command)
                Divider()
                Button("Undo") { tools.requestUndo.toggle() }
                    .keyboardShortcut("z", modifiers: .command)
                Button("Redo") { tools.requestRedo.toggle() }
                    .keyboardShortcut("z", modifiers: [.command, .shift])
                Button("Clear") { tools.requestClear.toggle() }
                    .keyboardShortcut("k", modifiers: .command)
            }
        }
    }
}
