// DrawingView.swift
import SwiftUI
import PencilKit

struct DrawingView: View {
    @EnvironmentObject private var tools: ToolState
    @State private var canvas = PKCanvasView()
    @State private var toolPicker = PKToolPicker()
    @State private var zoomScale: CGFloat = 1.0

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                controlBar
                ZoomableCanvasView(canvasView: $canvas,
                                   toolPicker: $toolPicker,
                                   tools: tools,
                                   zoomScale: $zoomScale)
                    .background(Color(UIColor.systemBackground))
                    .ignoresSafeArea(.container, edges: .bottom)
            }
            .navigationBarTitle("Drawing Pad", displayMode: .inline)
            .onAppear(perform: setupToolPicker)
            // react to keyboard command toggles
            .onChange(of: tools.requestUndo) {
                canvas.undoManager?.undo()
            }
            .onChange(of: tools.requestRedo) {
                canvas.undoManager?.redo()
            }
            .onChange(of: tools.requestClear) {
                canvas.drawing = PKDrawing()
            }

        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var controlBar: some View {
        HStack(spacing: 12) {
            Menu {
                Picker("Tool", selection: $tools.currentTool) {
                    Label("Pen", systemImage: "pencil.tip").tag(ToolState.Kind.pen)
                    Label("Marker", systemImage: "highlighter").tag(ToolState.Kind.marker)
                    Label("Pencil", systemImage: "pencil").tag(ToolState.Kind.pencil)
                    Label("Eraser", systemImage: "eraser").tag(ToolState.Kind.eraser)
                }
            } label: {
                Image(systemName: iconForTool(tools.currentTool))
            }

            ColorPicker("", selection: $tools.color)
                .labelsHidden()
                .frame(width: 44, height: 32)

            HStack {
                Image(systemName: "minus.circle")
                    .onTapGesture { tools.bumpWidth(-2) }
                Slider(value: $tools.lineWidth, in: 1...50, step: 1)
                    .frame(maxWidth: 240)
                Image(systemName: "plus.circle")
                    .onTapGesture { tools.bumpWidth(+2) }
            }
            .frame(maxWidth: 360)

            Spacer()

            Button {
                canvas.undoManager?.undo()
            } label: { Image(systemName: "arrow.uturn.backward") }
            .keyboardShortcut("z", modifiers: .command)

            Button {
                canvas.undoManager?.redo()
            } label: { Image(systemName: "arrow.uturn.forward") }
            .keyboardShortcut("z", modifiers: [.command, .shift])

            Button {
                canvas.drawing = PKDrawing()
            } label: { Image(systemName: "trash") }
            .keyboardShortcut("k", modifiers: .command)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }

    private func iconForTool(_ t: ToolState.Kind) -> String {
        switch t {
        case .pen: return "pencil.tip"
        case .marker: return "highlighter"
        case .pencil: return "pencil"
        case .eraser: return "eraser"
        }
    }

    private func setupToolPicker() {
        if #available(iOS 14.0, *) {
            canvas.drawingPolicy = .anyInput
        } else {
            canvas.allowsFingerDrawing = true
        }
        toolPicker.setVisible(true, forFirstResponder: canvas)
        toolPicker.addObserver(canvas)
        canvas.becomeFirstResponder()
    }
}
