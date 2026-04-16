# Quantel Story Builder (Fortran + Ada + Swift + Metal)

This project demonstrates a high-performance "physical computing" style demo using a hybrid technology stack, combining scientific computing, safe systems logic, and modern graphics.

## Tech Stack
- **Fortran (`fluid_core.f90`, `math_core.f90`)**: Handles high-performance fluid simulation and rasterization primitives.
- **Ada (`app_state.adb`, `scene_graph.adb`)**: Manages the application state, node-tree scene graph, and position snapping logic with high safety.
- **Swift (`ContentView.swift`, `MetalRenderer.swift`)**: Provides a refined SwiftUI interface and orchestrates the Metal rendering pipeline.
- **Metal (`Shaders.metal`)**: GPU-accelerated rendering for fluid densities and particle systems (200k agents).

## Build and Initialization Notes

### Ada Elaboration Requirement
When using Ada as a library within a Swift/C program, the Ada runtime must be explicitly initialized. Failure to do so results in a `PROGRAM_ERROR : access before elaboration`.

1.  **Generate Binder Code**: Use `gnatbind -n` to generate `adainit` and `adafinal` routines.
2.  **Initialize**: Call `adainit()` at the start of the application (located in `PaintboxApp` in `ContentView.swift`).

### Linking
The application requires static linking of the Ada and Fortran runtimes to ensure portability:
- **Ada**: `libgnat.a`, `libheapt_w.a` (for nested function pointers/trampolines).
- **Fortran**: `libgfortran.a`.

## How to Run

1.  **Build Ada Core**:
    ```bash
    cd demo/core_ada/app_state
    alr build
    # Generate and compile binder
    alr exec -- gnatbind -n -o b__app_state.adb obj/development/app_state.ali
    alr exec -- gcc -c b__app_state.adb -o obj/development/b__app_state.o
    # Bundle into library
    alr exec -- ar rcs lib/libApp_State.a obj/development/*.o
    ```

2.  **Build Fortran Core**:
    ```bash
    gfortran -c demo/core_fortran/math_core.f90 demo/core_fortran/fluid_core.f90
    ar rcs libfluid_core.a math_core.o fluid_core.o
    ```

3.  **Compile Shaders**:
    ```bash
    xcrun -sdk macosx metal -c demo/app_swift/Shaders.metal -o Shaders.air
    xcrun -sdk macosx metallib Shaders.air -o default.metallib
    ```

4.  **Link Final Binary**:
    ```bash
    swiftc -o StoryBuilderDemo \
      demo/app_swift/ContentView.swift \
      demo/app_swift/MetalRenderer.swift \
      -import-objc-header demo/app_swift/Bridging-Header.h \
      -Ldemo/core_ada/app_state/lib -lApp_State \
      -L. -lfluid_core \
      $(alr exec -- gcc -print-file-name=adalib/libgnat.a) \
      $(alr exec -- gcc -print-file-name=libheapt_w.a) \
      -L$(gfortran --print-search-dirs | grep libraries | cut -d= -f2 | cut -d: -f1) -lgfortran \
      -Xlinker -u -Xlinker _adainit \
      -Xlinker -u -Xlinker _adafinal \
      -Xlinker -dead_strip
    ```

5.  **Execute**:
    ```bash
    ./StoryBuilderDemo
    ```

## Paradigm: Hybrid Systems Architecture
This project follows a "Systems-First" design:
- **Simulation**: Fortran (Arrays & Loops)
- **State/Safety**: Ada (Tagged Types & Containers)
- **UI/UX**: Swift (Declarative UI)
- **Visuals**: Metal (Parallel Compute)
