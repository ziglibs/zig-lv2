const std = @import("std");
pub const c = @import("c.zig");

pub usingnamespace @import("urid.zig");

pub usingnamespace @import("atom/atom.zig");
pub usingnamespace @import("atom/forge.zig");

pub usingnamespace @import("state.zig");
pub usingnamespace @import("utils.zig");

pub const utils = @import("utils.zig");

//const ra = @import("random_access.zig");

pub const Descriptor = c.LV2_Descriptor;

pub fn Handlers(comptime Handle_: type) type {
    return struct {
        run: ?fn (handle: *Handle_, samples: u32) void = null,
        instantiate: ?fn (handle: *Handle_, descriptor: *const Descriptor, rate: f64, bundle_path: []const u8, features: utils.Features) anyerror!void = null,
        activate: ?fn (handle: *Handle_) void = null,
        deactivate: ?fn (handle: *Handle_) void = null,
        extensionData: ?fn(uri: []const u8) ?*anyopaque = null
    };
}

pub const Plugin = struct {
    uri: []const u8,
    Handle: type,

    pub fn exportPlugin(comptime self: Plugin, comptime handlers_: Handlers(self.Handle)) void {
        const lv = struct {
            const URI_ = self.uri;
            const handlers = handlers_;
            const Handle__ = self.Handle;

            fn toHandle(instance: c.LV2_Handle) *Handle__ {
                return @ptrCast(@alignCast(instance));
            }

            pub fn instantiate(descriptor: [*c]const Descriptor, rate: f64, bundle_path: [*c]const u8, features: [*c]const [*c]const c.LV2_Feature) callconv(.C) c.LV2_Handle {

                const handle = std.heap.c_allocator.create(Handle__) catch {
                    std.debug.print("Yeah you're kinda screwed!", .{});
                    @trap();
                    //std.os.exit(1);
                };

                if (handlers.instantiate) |act| {
                    const feats = utils.Features.init(features);
                    act(handle, @ptrCast(descriptor), rate, std.mem.span(bundle_path), feats) catch {
                    std.heap.c_allocator.destroy(handle);
                    @trap();
                    };
                    //std.os.exit(1);
                }

                return @ptrCast(handle);
            }

            pub fn cleanup(instance: c.LV2_Handle) callconv(.C) void {
                std.heap.c_allocator.destroy(toHandle(instance));
            }

            pub fn connect_port(instance: c.LV2_Handle, port: u32, data: ?*anyopaque) callconv(.C) void {
                var hnd = toHandle(instance);

                inline for (std.meta.fields(@TypeOf(hnd.*)), 0..) |field, i| {
                    if (i == port) {
                        if (@typeInfo(field.type) != .pointer) {
                            if (@hasDecl(field.type, "connectPort")) @field(@field(hnd, field.name), "connectPort")(data);
                        } else if (data != null) {
                            @field(hnd, field.name) = @ptrCast(@alignCast(data));
                            std.debug.print("._. {d} {*} {*}\n", .{i, data, @field(hnd, field.name)});
                        } // NOTE: if the pointer is null nothing happens
                    }
                }
            }

            pub fn activate(instance: c.LV2_Handle) callconv(.C) void {
                if (handlers.activate) |act| act(toHandle(instance));
            }

            pub fn deactivate(instance: c.LV2_Handle) callconv(.C) void {
                if (handlers.deactivate) |deact| deact(toHandle(instance));
            }

            pub fn extension_data(uri: [*c]const u8) callconv(.C) ?*anyopaque {
                if (handlers.extensionData) |rn| return rn(std.mem.span(uri));
                return null;
            }

            pub fn run(instance: c.LV2_Handle, n_samples: u32) callconv(.C) void {
                if (handlers.run) |rn| rn(toHandle(instance), n_samples);
            }

            pub const __globalDescriptor = Descriptor{ .URI = URI_.ptr, .instantiate = instantiate, .connect_port = connect_port, .activate = activate, .run = run, .deactivate = deactivate, .cleanup = cleanup, .extension_data = extension_data };

            pub fn lv2_descriptor(index: u32) callconv(.C) [*c]const Descriptor {
                return if (index == 0) &__globalDescriptor else null;
            }
        };

        @export(&lv.instantiate, .{ .name = "instantiate", .linkage = .strong });
        @export(&lv.connect_port, .{ .name = "connect_port", .linkage = .strong });
        @export(&lv.activate, .{ .name = "activate", .linkage = .strong });
        @export(&lv.run, .{ .name = "run", .linkage = .strong });
        @export(&lv.deactivate, .{ .name = "deactivate", .linkage = .strong });
        @export(&lv.cleanup, .{ .name = "cleanup", .linkage = .strong });
        @export(&lv.extension_data, .{ .name = "extension_data", .linkage = .strong });
        @export(&lv.lv2_descriptor, .{ .name = "lv2_descriptor", .linkage = .strong });
    }
};
