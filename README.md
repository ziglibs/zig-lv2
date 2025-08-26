# zig-lv2

A toolkit for LV2 plugin authors written in Zig.

**WARNING: Here be dragons; tons of LV2 features aren't implemented and this isn't ready for production at all.**

## Zig version
Zig 0.15.1

## Installing
```bash
git clone --recurse-submodules https://github.com/ziglibs/zig-lv2
```

## Getting Started
Check out the example in `examples` which contains both sample Zig code as well as its corresponding Turtle manifest.

Build the example plugins with:

```bash
zig build examples
```

Then add `zig-out/` to the LV2 plugins path in your host.

There are also an example `build.zig` file you can use to build your plugin out of this tree:

```bash
cp -r zig-lv2/examples/amp zig-amp
cd zig-amp/
zig fetch --save ../zig-lv2/
zig build
```

