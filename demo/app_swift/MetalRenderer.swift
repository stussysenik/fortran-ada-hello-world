import MetalKit
import SwiftUI
import simd

class MetalRenderer: NSObject, MTKViewDelegate {
    var device: MTLDevice!
    var commandQueue: MTLCommandQueue!
    var pipelineState: MTLRenderPipelineState!
    var particlePipelineState: MTLRenderPipelineState!
    var time: Float = 0
    
    let NX: Int = 144
    let NY: Int = 256
    let MAX_PARTICLES: Int = 200000
    var densityTexture: MTLTexture!
    
    var mousePos: CGPoint = .zero
    var prevMousePos: CGPoint = .zero
    var isMouseDown: Bool = false
    
    var uiColor: simd_float3 = .init(0.96, 0.97, 0.98)
    var galleryIndex: Int32 = 0

    init(device: MTLDevice) {
        self.device = device
        self.commandQueue = device.makeCommandQueue()
        
        let libraryURL = URL(fileURLWithPath: "default.metallib")
        let library = try! device.makeLibrary(URL: libraryURL)
        
        // Background/Fluid Pipeline
        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.vertexFunction = library.makeFunction(name: "vertex_main")
        pipelineDescriptor.fragmentFunction = library.makeFunction(name: "fragment_main")
        pipelineDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
        pipelineState = try! device.makeRenderPipelineState(descriptor: pipelineDescriptor)
        
        // Particle Pipeline
        let pDescriptor = MTLRenderPipelineDescriptor()
        pDescriptor.vertexFunction = library.makeFunction(name: "particle_vertex")
        pDescriptor.fragmentFunction = library.makeFunction(name: "particle_fragment_sprite")
        pDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
        pDescriptor.colorAttachments[0].isBlendingEnabled = true
        pDescriptor.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
        pDescriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        particlePipelineState = try! device.makeRenderPipelineState(descriptor: pDescriptor)
        
        let texDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r32Float, width: NX + 2, height: NY + 2, mipmapped: false)
        texDesc.usage = [.shaderRead]
        densityTexture = device.makeTexture(descriptor: texDesc)
        
        fluid_init()
        super.init()
        
        // Initial setup for the Story Builder
        add_shape(1, 0.4, 0.4) // A rect
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        time += 1.0 / 60.0
        
        if isMouseDown {
            var sx: Float = 0
            var sy: Float = 0
            resolve_snap(Float(mousePos.x), Float(mousePos.y), &sx, &sy)
            let snappedMousePos = CGPoint(x: CGFloat(sx), y: CGFloat(sy))

            let gridX = Int(snappedMousePos.x * CGFloat(NX))
            let gridY = Int((1.0 - snappedMousePos.y) * CGFloat(NY))
            let vx = Float(snappedMousePos.x - prevMousePos.x) * 150.0
            let vy = Float(-(mousePos.y - prevMousePos.y)) * 150.0

            fluid_add_density(Int32(gridX), Int32(gridY), 15.0)
            fluid_add_velocity(Int32(gridX), Int32(gridY), vx, vy)

            // Update the first shape for demo purposes
            update_shape(1, Float(snappedMousePos.x), Float(1.0 - snappedMousePos.y))

            // Deterministic particles
            for i in 0..<100 {
                let rx = Float(sin(Double(i) * 0.123)) * 0.01
                let ry = Float(cos(Double(i) * 0.456)) * 0.01
                fluid_add_particle(Float(snappedMousePos.x) + rx, Float(1.0 - snappedMousePos.y) + ry)
            }
            prevMousePos = snappedMousePos
        } else {
            prevMousePos = mousePos
        }

        var stability: Float = 0
        assured_step(1.0/60.0, &stability)

        galleryIndex = Int32(get_gallery_index())
        uiColor = .init(get_ui_color_r(), get_ui_color_g(), get_ui_color_b())

        if let densityPtr = get_density_ptr() {
            let region = MTLRegionMake2D(0, 0, NX + 2, NY + 2)
            densityTexture.replace(region: region, mipmapLevel: 0, withBytes: densityPtr, bytesPerRow: (NX + 2) * 4)
        }
        
        guard let commandBuffer = commandQueue.makeCommandBuffer(),
              let renderPassDescriptor = view.currentRenderPassDescriptor,
              let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else { return }
        
        // Draw Background/Fluid
        renderEncoder.setRenderPipelineState(pipelineState)
        renderEncoder.setFragmentTexture(densityTexture, index: 0)
        renderEncoder.setFragmentBytes(&uiColor, length: MemoryLayout<simd_float3>.stride, index: 0)
        renderEncoder.setFragmentBytes(&time, length: MemoryLayout<Float>.stride, index: 1)
        renderEncoder.setFragmentBytes(&galleryIndex, length: MemoryLayout<Int32>.stride, index: 2)
        renderEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        
        // Draw Particles (if in particle mode or just always as a layer)
        if galleryIndex == 1 {
            renderEncoder.setRenderPipelineState(particlePipelineState)
            if let px = get_particles_x_ptr(), let py = get_particles_y_ptr() {
                renderEncoder.setVertexBytes(px, length: MAX_PARTICLES * 4, index: 0)
                renderEncoder.setVertexBytes(py, length: MAX_PARTICLES * 4, index: 1)
                renderEncoder.setFragmentBytes(&uiColor, length: MemoryLayout<simd_float3>.stride, index: 0)
                renderEncoder.drawPrimitives(type: .point, vertexStart: 0, vertexCount: MAX_PARTICLES)
            }
        }
        
        renderEncoder.endEncoding()
        if let drawable = view.currentDrawable { commandBuffer.present(drawable) }
        commandBuffer.commit()
    }
}
