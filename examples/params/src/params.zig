const std = @import("std");
const lv2 = @import("lv2");

pub const URIs = struct {
    atom_path: u32,
    atom_resource: u32,
    atom_sequence: u32,
    atom_urid: u32,
    atom_event_transfer: u32,
    state_changed: u32,
    midi_event: u32,
    patch_set: u32,
    patch_subject: u32,
    patch_property: u32,
    patch_value: u32,

    pub fn map(self: *@This(), map_: *lv2.urid.URIDMap) void {
        self.atom_path = map_.map(lv2.c.LV2_ATOM__Path);
        self.atom_resource = map_.map(lv2.c.LV2_ATOM__Resource);
        self.atom_sequence = map_.map(lv2.c.LV2_ATOM__Sequence);
        self.atom_urid = map_.map(lv2.c.LV2_ATOM__URID);
        self.atom_event_transfer = map_.map(lv2.c.LV2_ATOM__eventTransfer);
        self.state_changed = map_.map(lv2.c.LV2_STATE__StateChanged);
        self.midi_event = map_.map(lv2.c.LV2_MIDI__MidiEvent);
        self.patch_set = map_.map(lv2.c.LV2_PATCH__Set);
        self.patch_subject = map_.map(lv2.c.LV2_PATCH__subject);
        self.patch_property = map_.map(lv2.c.LV2_PATCH__property);
        self.patch_value = map_.map(lv2.c.LV2_PATCH__value);
    }
};

pub const StateManager = lv2.state.StateManager(
    struct {
        aint:      lv2.atom.AtomInt,
        along:     lv2.atom.AtomLong,
        afloat:    lv2.atom.AtomFloat,
        adouble:   lv2.atom.AtomDouble,
        abool:     lv2.atom.AtomBool,
        astring:   lv2.atom.AtomString(1024),
        apath:     lv2.atom.AtomPath(1024),
        lfo:       lv2.atom.AtomFloat,
        spring:    lv2.atom.AtomFloat
    },
    Params.Handle
);

pub const Params = lv2.Plugin{
    .uri = "http://augustera.me/params",
    .Handle = struct {
        // Ports
        in: *lv2.atom.AtomSequence,
        out: *lv2.atom.AtomSequence,

        // Features
        map: *lv2.urid.URIDMap,
        unmap: *lv2.urid.URIDUnmap,
        forge: lv2.atom.forge.AtomForge,

        // URIs
        uris: URIs,

        // State
        state_manager: StateManager,

        //out_frame : lv2.AtomForgeFrame
    },
};

comptime {
    Params.exportPlugin(.{
        .instantiate = instantiate,
        .run = run,
        .activate = activate,
        .deactivate = deactivate,
        .extensionData = extensionData
    });
}

fn instantiate (
    handle: *Params.Handle,
    descriptor: *const lv2.Descriptor,
    rate: f64,
    bundle_path: []const u8,
    features: lv2.Features
) anyerror!void {
    _ = descriptor;
    _ = rate;
    _ = bundle_path;

    handle.map = features.query(lv2.urid.URIDMap).?;
    handle.unmap = features.query(lv2.urid.URIDUnmap).?;
    handle.forge.init(handle.map);

    handle.uris.map(handle.map);
    handle.state_manager.map(Params.uri, handle.map);
}

fn activate(handle: *Params.Handle) void {
    _ = handle;
}

fn deactivate(handle: *Params.Handle) void {
    // debug_file.close();
    _ = handle;
}

fn log(comptime f: []const u8, a: anytype) void {
    var debug_file = std.fs.cwd().createFile("C:/Programming/Zig/zig-lv2/log.b", .{}) catch {std.process.exit(1);};
    debug_file.writer().print(f, a) catch {};
}

fn run(handle: *Params.Handle, samples: u32) void {
    _ = samples;

    // TODO:
    // in eg-params, the input event loop handles patch_get events that emit the value of the object and puts them somewhere, as generic values? as setting other properties?
    // the spring thing emmits patch_set events with its value all the way down

    // handle input events
    var iter = handle.in.iterator();
    while (iter.next()) |event| {
         var obj = event.toAtomObject();
         if (obj.body.kind == handle.uris.patch_set) {
            var subject: ?*lv2.atom.AtomURID = null;
            var property: ?*lv2.atom.AtomURID = null;
             var value: ?*lv2.atom.Atom = null;

             obj.query(&[_]lv2.atom.AtomObjectQuery{
                 .{ .key = handle.uris.patch_subject, .value = @ptrCast(&subject) },
                 .{ .key = handle.uris.patch_property, .value = @ptrCast(&property) },
                 .{ .key = handle.uris.patch_value, .value = &value }
             });

             handle.state_manager.setParameter(property.?.body, value.?);
        } else {
            std.debug.print("run() TODO: handle event kind {}\n", .{obj.body.kind});
        }
    }

    const out_size = handle.out.atom.size;
    handle.forge.setBuffer(handle.out.toBuffer(), out_size);

    var out_frame : lv2.atom.forge.AtomForgeFrame = std.mem.zeroes(lv2.atom.forge.AtomForgeFrame);
    _ = handle.forge.writeSequenceHead(&out_frame, 0);

    if ( handle.state_manager.state.spring.body > 0.0 ) {

        if ( handle.state_manager.state.spring.body >= 0.001 ) {
            handle.state_manager.state.spring.body -= 0.001;
        } else {
            handle.state_manager.state.spring.body = 0.0;
        }

        // spring value patch set event

        _ = handle.forge.writeFrameTime(0);
        var spring_frame : lv2.atom.forge.AtomForgeFrame = std.mem.zeroes(lv2.atom.forge.AtomForgeFrame);
        _ = handle.forge.writeObject(&spring_frame, 0, handle.uris.patch_set);
        _ = handle.forge.writeKey(handle.uris.patch_property);
        _ = handle.forge.writeAtomURID(handle.state_manager.state_urid_map.spring);
        _ = handle.forge.writeKey(handle.uris.patch_value);
        _ = handle.forge.writeAtomFloat(handle.state_manager.state.spring.body);
        handle.forge.pop(&spring_frame);
    }

    handle.forge.pop(&out_frame);
}

fn extensionData(uri: []const u8) ?*anyopaque {
    if (StateManager.extensionData(uri)) |ext| return ext;
    return null;
}

pub const panic = std.debug.FullPanic(myPanic);

fn myPanic(msg: []const u8, first_trace_addr: ?usize) noreturn {
    _ = first_trace_addr;
    std.debug.print("Panic! {s}\n", .{msg});
    std.process.exit(1);
}
