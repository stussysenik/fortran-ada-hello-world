#include <metal_stdlib>
using namespace metal;

struct VertexOut {
    float4 position [[position]];
    float2 uv;
};

struct ParticleOut {
    float4 position [[position]];
    float pointSize [[point_size]];
    float age;
};

vertex VertexOut vertex_main(uint vertexID [[vertex_id]]) {
    float2 grid[3] = {
        float2(-1, -1),
        float2( 3, -1),
        float2(-1,  3)
    };
    VertexOut out;
    out.position = float4(grid[vertexID], 0, 1);
    out.uv = grid[vertexID] * 0.5 + 0.5;
    return out;
}

fragment float4 fragment_main(VertexOut in [[stage_in]],
                               texture2d<float> densityTexture [[texture(0)]],
                               constant float3 &uiColor [[buffer(0)]],
                               constant float &time [[buffer(1)]],
                               constant int &galleryIndex [[buffer(2)]]) {
    constexpr sampler s(address::clamp_to_edge, filter::linear);
    float density = densityTexture.sample(s, in.uv).r;
    
    float3 fluidColor;
    if (galleryIndex == 1) { // Particle Mode (background)
        fluidColor = uiColor; 
    } else {
        // Sophisticated LCH-like blending for Ink/Vapor
        float3 inkColor = float3(0.05, 0.05, 0.1); 
        fluidColor = mix(uiColor, inkColor, density * 0.9);
    }
    
    // Physical grain
    float noise = (fract(sin(dot(in.uv * time, float2(12.9898, 78.233))) * 43758.5453) - 0.5) * 0.015;
    fluidColor += noise;

    float vignette = 1.0 - length(in.uv - 0.5) * 0.4;
    return float4(fluidColor * vignette, 1.0);
}

// Particle Rendering
vertex ParticleOut particle_vertex(uint i [[vertex_id]],
                                   constant float *p_x [[buffer(0)]],
                                   constant float *p_y [[buffer(1)]]) {
    ParticleOut out;
    float x = p_x[i] * 2.0 - 1.0;
    float y = (1.0 - p_y[i]) * 2.0 - 1.0;
    out.position = float4(x, y, 0, 1);
    out.pointSize = 1.5; 
    return out;
}

fragment float4 particle_fragment(ParticleOut in [[stage_in]],
                                   constant float3 &uiColor [[buffer(0)]]) {
    // Soft ink drop shape
    // For point sprites, we use point_coord
    return float4(0.1, 0.1, 0.2, 0.6);
}

fragment float4 particle_fragment_sprite(float2 pc [[point_coord]],
                                          constant float3 &uiColor [[buffer(0)]]) {
    float d = length(pc - 0.5);
    if (d > 0.5) discard_fragment();
    float alpha = smoothstep(0.5, 0.2, d) * 0.5;
    return float4(0.0, 0.0, 0.0, alpha);
}
