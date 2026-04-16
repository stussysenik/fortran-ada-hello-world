import SwiftUI
import MetalKit

struct MetalView: NSViewRepresentable {
    let renderer: MetalRenderer

    func makeNSView(context: Context) -> MTKView {
        let mtkView = MTKView()
        mtkView.device = renderer.device
        mtkView.delegate = renderer
        mtkView.preferredFramesPerSecond = 60
        mtkView.enableSetNeedsDisplay = false
        mtkView.isPaused = false
        mtkView.colorPixelFormat = .bgra8Unorm
        return mtkView
    }

    func updateNSView(_ nsView: MTKView, context: Context) {}
}

struct MouseHandler: NSViewRepresentable {
    let renderer: MetalRenderer

    class MouseView: NSView {
        let renderer: MetalRenderer
        init(renderer: MetalRenderer) {
            self.renderer = renderer
            super.init(frame: .zero)
            addTrackingArea(NSTrackingArea(rect: .zero, options: [.activeInKeyWindow, .inVisibleRect, .mouseMoved, .mouseEnteredAndExited, .enabledDuringMouseDrag], owner: self, userInfo: nil))
        }
        required init?(coder: NSCoder) { fatalError() }

        override func mouseDown(with event: NSEvent) { renderer.isMouseDown = true }
        override func mouseUp(with event: NSEvent) { renderer.isMouseDown = false }
        override func mouseDragged(with event: NSEvent) { updateMouse(event) }
        override func mouseMoved(with event: NSEvent) { updateMouse(event) }
        
        override func keyDown(with event: NSEvent) {
            if event.keyCode == 124 { // Right arrow
                next_gallery()
            } else if event.keyCode == 123 { // Left arrow
                prev_gallery()
            } else if event.charactersIgnoringModifiers == "e" {
                export_to_ppm("story_export.ppm")
                print("Exported to story_export.ppm")
            }
        }

        private func updateMouse(_ event: NSEvent) {
            let loc = convert(event.locationInWindow, from: nil)
            renderer.mousePos = CGPoint(x: loc.x / bounds.width, y: loc.y / bounds.height)
        }
        override var acceptsFirstResponder: Bool { true }
    }

    func makeNSView(context: Context) -> MouseView { 
        let view = MouseView(renderer: renderer)
        DispatchQueue.main.async { view.window?.makeFirstResponder(view) }
        return view
    }
    func updateNSView(_ nsView: MouseView, context: Context) {}
}

struct ContentView: View {
    let renderer: MetalRenderer
    @State private var galleryName: String = "Fluid Ink"
    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack(spacing: 0) {
            // Sidebar - Notion-like refined UI
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("QUANTEL")
                        .font(.system(size: 10, weight: .black))
                        .foregroundStyle(.black.opacity(0.3))
                    Text("Story Builder")
                        .font(.system(size: 20, weight: .bold, design: .serif))
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    NavItem(icon: "flowchart", label: "Solver", sub: "Fortran 144x256")
                    NavItem(icon: "shield", label: "Assurance", sub: "Ada Node-Tree")
                    NavItem(icon: "sparkles", label: "Particles", sub: "200k Agents")
                }
                
                Spacer()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("GALLERY")
                        .font(.system(size: 10, weight: .black))
                        .foregroundStyle(.black.opacity(0.3))
                    Text(galleryName)
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .textCase(.uppercase)
                }
            }
            .padding(40)
            .frame(width: 300)
            .background(Color(white: 0.98))
            
            // Vertical Story Canvas
            ZStack {
                Color(white: 0.94).ignoresSafeArea()
                
                ZStack {
                    MetalView(renderer: renderer)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .shadow(color: .black.opacity(0.15), radius: 40, x: 0, y: 20)
                    
                    MouseHandler(renderer: renderer)
                    
                    // Typography Overlay
                    VStack {
                        Spacer()
                        Text("GLYPH\nSTORY")
                            .font(.system(size: 120, weight: .black, design: .serif))
                            .lineSpacing(-30)
                            .foregroundStyle(.white)
                            .blendMode(.overlay)
                            .multilineTextAlignment(.center)
                            .padding(.bottom, 60)
                    }
                }
                .aspectRatio(9/16, contentMode: .fit)
                .padding(60)
            }
            .frame(maxWidth: .infinity)
        }
        .onReceive(timer) { _ in
            let idx = get_gallery_index()
            switch idx {
            case 0: galleryName = "Fluid Ink"
            case 1: galleryName = "High-Density Particles"
            case 2: galleryName = "Typography Vapor"
            default: galleryName = "Unknown"
            }
        }
    }
}

struct NavItem: View {
    let icon: String
    let label: String
    let sub: String
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .frame(width: 28, height: 28)
                .background(.white)
                .cornerRadius(6)
                .shadow(color: .black.opacity(0.05), radius: 2)
            
            VStack(alignment: .leading, spacing: 0) {
                Text(label)
                    .font(.system(size: 13, weight: .semibold))
                Text(sub)
                    .font(.system(size: 11))
                    .foregroundStyle(.black.opacity(0.4))
            }
        }
    }
}

@main
struct PaintboxApp: App {
    static let renderer: MetalRenderer = {
        adainit()
        guard let device = MTLCreateSystemDefaultDevice() else { fatalError("Metal is not supported") }
        return MetalRenderer(device: device)
    }()
    
    var body: some Scene {
        WindowGroup {
            ContentView(renderer: Self.renderer)
                .frame(minWidth: 1200, minHeight: 900)
        }
        .windowStyle(.hiddenTitleBar)
    }
}
