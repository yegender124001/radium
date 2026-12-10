# Radium
*Just another UI library written in zig*

Radium is supposed to be used in making the desktop user interface for the coldflame OS and also for the desktop shell of the OS. So, I will add the support for the layer shell as well.

### AI Policy
I just hate AI. No AI is allowed to generate code. You are supposed to write every code if you want to contribute.

AI is allowed to see the documentations, examples and to help in conversations and also in doing boilerplate code as well.

### TODOs
- [ ] Custom Platform Support (supposed to be used to implement the DRM/KMS backend for the compositor)
  - [ ] Backend Entrypoint (Allows the backend to register itself and create windows and the backing stores)
  - [ ] Backend Window (Representation of the Window for the Platform layer)
  - [ ] Backend BackingStore (Representation of the BackingStore for the Platform Layer)
- [ ] Types (Custom types we might need to ease up things)
  - [ ] Color
  - [x] Signals
  - [ ] Vectors
- [ ] Primitives
  - [ ] Window 
  - [ ] Application (The application singleton. Manages platform and dbus stuff)
  - [ ] Item (Allows to implement visual things with a custom draw function)
  - [ ] Layout (Allows to align the Items with a custom layout function)
  - [ ] MouseArea (Recieves mouse input in that region, using signals)
- [ ] Widgets
  - [ ] Button
  - [ ] Label
  - [ ] Text Field
  - [ ] Image
  - [ ] Icons
- [ ] Layouts
  - [ ] Stack Layout
  - [ ] Row Layout
  - [ ] Grid Layout
- [ ] Wayland Integration
  - [ ] Basic Window Implementation
  - [ ] Wayland Input Implementation
  - [ ] Backing Store with Vulkan
  - [ ] Layer Shell Support
  - [ ] Support for wayland Extensions
- [ ] D-Bus Integration
- [ ] Making this thing stable

It's supposed to changed and new things will be added.
