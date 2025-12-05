#import <Cocoa/Cocoa.h>
#import <Metal/Metal.h>
#import <MetalKit/MetalKit.h>
#import <QuartzCore/CAMetalLayer.h>
#include <array>

struct Vertex {
    vector_float2 position;
    vector_float4 color;
};

@interface TriangleRenderer : NSObject<MTKViewDelegate>
- (instancetype)initWithDevice:(id<MTLDevice>)device;
@end

@implementation TriangleRenderer {
    id<MTLDevice> _device;
    id<MTLRenderPipelineState> _pipelineState;
    id<MTLCommandQueue> _commandQueue;
    id<MTLBuffer> _vertexBuffer;
}

- (instancetype)initWithDevice:(id<MTLDevice>)device {
    self = [super init];
    if (self) {
        _device = device;
        [self buildResources];
    }
    return self;
}

- (void)buildResources {
    std::array<Vertex, 3> vertices = {{
        {{-0.8f, -0.8f}, {1.0f, 0.0f, 0.0f, 1.0f}},
        {{0.8f, -0.8f}, {0.0f, 1.0f, 0.0f, 1.0f}},
        {{0.0f, 0.8f}, {0.0f, 0.0f, 1.0f, 1.0f}}
    }};

    _vertexBuffer = [_device newBufferWithBytes:vertices.data()
                                         length:sizeof(vertices)
                                        options:MTLResourceStorageModeShared];

    _commandQueue = [_device newCommandQueue];

    NSString *shaderSource =
        @"#include <metal_stdlib>\n"
         "using namespace metal;\n"
         "struct Vertex { float2 position; float4 color; }; \n"
         "struct VertexOut { float4 position [[position]]; float4 color; }; \n"
         "vertex VertexOut vertex_main(const device Vertex* vertices [[buffer(0)]],\n"
         "                              uint vid [[vertex_id]]) { \n"
         "    VertexOut out; \n"
         "    out.position = float4(vertices[vid].position, 0.0, 1.0); \n"
         "    out.color = vertices[vid].color; \n"
         "    return out; \n"
         "} \n"
         "fragment float4 fragment_main(VertexOut in [[stage_in]]) { \n"
         "    return in.color; \n"
         "}";

    NSError *error = nil;
    MTLCompileOptions *options = [[MTLCompileOptions alloc] init];
    id<MTLLibrary> library =
        [_device newLibraryWithSource:shaderSource options:options error:&error];
    if (!library) {
        NSLog(@"Failed to compile Metal shaders: %@", error);
        return;
    }

    id<MTLFunction> vertexFunction = [library newFunctionWithName:@"vertex_main"];
    id<MTLFunction> fragmentFunction = [library newFunctionWithName:@"fragment_main"];

    MTLRenderPipelineDescriptor *pipelineDescriptor =
        [[MTLRenderPipelineDescriptor alloc] init];
    pipelineDescriptor.vertexFunction = vertexFunction;
    pipelineDescriptor.fragmentFunction = fragmentFunction;
    pipelineDescriptor.colorAttachments[0].pixelFormat = MTLPixelFormatBGRA8Unorm;

    _pipelineState =
        [_device newRenderPipelineStateWithDescriptor:pipelineDescriptor error:&error];
    if (!_pipelineState) {
        NSLog(@"Failed to create pipeline state: %@", error);
    }
}

- (void)mtkView:(MTKView *)view drawableSizeWillChange:(CGSize)size {
    (void)view;
    (void)size;
}

- (void)drawInMTKView:(MTKView *)view {
    if (!_pipelineState || !_vertexBuffer) {
        return;
    }

    MTLRenderPassDescriptor *descriptor = view.currentRenderPassDescriptor;
    if (!descriptor || !view.currentDrawable) {
        return;
    }

    id<MTLCommandBuffer> commandBuffer = [_commandQueue commandBuffer];
    id<MTLRenderCommandEncoder> encoder =
        [commandBuffer renderCommandEncoderWithDescriptor:descriptor];

    [encoder setRenderPipelineState:_pipelineState];
    [encoder setVertexBuffer:_vertexBuffer offset:0 atIndex:0];
    [encoder drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];
    [encoder endEncoding];

    [commandBuffer presentDrawable:view.currentDrawable];
    [commandBuffer commit];
}

@end

int main(int argc, char *argv[]) {
    (void)argc;
    (void)argv;

    @autoreleasepool {
        NSApplication *app = [NSApplication sharedApplication];
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];

        id<MTLDevice> device = MTLCreateSystemDefaultDevice();
        if (!device) {
            NSLog(@"Metal is not supported on this Mac.");
            return -1;
        }

        NSRect frame = NSMakeRect(0, 0, 800, 600);
        NSWindowStyleMask style = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                                  NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable;
        NSWindow *window = [[NSWindow alloc] initWithContentRect:frame
                                                       styleMask:style
                                                         backing:NSBackingStoreBuffered
                                                           defer:NO];
        window.title = @"Metal Triangle";

        MTKView *view = [[MTKView alloc] initWithFrame:frame device:device];
        view.colorPixelFormat = MTLPixelFormatBGRA8Unorm;
        view.clearColor = MTLClearColorMake(0.05, 0.05, 0.08, 1.0);
        view.preferredFramesPerSecond = 60;
        view.paused = NO;
        view.enableSetNeedsDisplay = NO;

        TriangleRenderer *renderer = [[TriangleRenderer alloc] initWithDevice:device];
        view.delegate = renderer;

        window.contentView = view;
        [window center];
        [window makeKeyAndOrderFront:nil];
        [app activateIgnoringOtherApps:YES];

        [app run];
    }

    return 0;
}
