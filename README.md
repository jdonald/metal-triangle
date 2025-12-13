Metal Triangle (C++)
====================

Small macOS desktop app that opens a Cocoa window and uses Metal to draw a single triangle
with red, green, and blue corners, producing smooth gradients across the face.

![sample screenshot](screenshot.png)

Requirements
------------
- macOS Tahoe (or newer) with Xcode command-line tools installed
- Metal-compatible GPU (any modern Mac should qualify)

Build and Run
-------------
- `make app` (or `make bundle`) builds a `.app` bundle at `build/MetalTriangleApp.app`
- `make run` builds (if needed) and launches the app via `open build/MetalTriangleApp.app`
- `make clean` removes the build directory

Notes
-----
- The renderer is implemented in C++/Objective-C++ (`src/MetalTriangleApp.mm`) and compiles
  shaders at runtime from inline Metal source.
- If you close the window, the process exits cleanly.
- This project is an experiment in Vibe coding using OpenAI Codex. The initial prompt was:
  "Make a macOS desktop application in C++ using Metal to draw a triangle with red, green, blue
  corners and the expected gradients in between. It need only be compatible with macOS Tahoe,
  not older versions of macOS." The resulting app is a step up from an early 2024 attempt by the
  author, which previously only produced a crashing program that ChatGPT could not debug.
