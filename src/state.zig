const std = @import("std");
const lv2 = @import("lv2.zig");

const StateStatus = enum(c_int) {
    state_success = 0,
    state_err_unknown = 1,
    state_err_bad_type = 2,
    state_err_bad_flags = 3,
    state_err_no_feature = 4,
    state_err_no_property = 5,
    state_err_no_space = 6,
    _,
};

pub fn StateMap(comptime State: type) type {
    var fields: [std.meta.fields(State).len]std.builtin.Type.StructField = undefined;

    for (std.meta.fields(State), 0..) |field, i| {
        fields[i] = .{
            .name = field.name,
            .type = u32,
            .default_value_ptr = null,
            .is_comptime = false,
            .alignment = @alignOf(u32),
        };
    }

    return @Type(.{
        .@"struct" = .{
            .layout = .auto,
            .fields = &fields,
            .decls = &[_]std.builtin.Type.Declaration{},
            .is_tuple = false,
        }
    });
}

pub fn StateManager(comptime State: type, comptime PluginHandle: type) type {
    //var SM = StateMap(State);
    return struct {
        const Self = @This();

        state: State,
        state_urid_map: StateMap(State),
        state_type_map: StateMap(State),

        pub fn map(self: *Self, comptime uri: []const u8, map_: *lv2.urid.URIDMap) void {

            inline for (std.meta.fields(State)) |field| {
                @field(self.state_urid_map, field.name) = map_.map(uri ++ "#" ++ field.name);
                @field(self.state_type_map, field.name) = map_.map(field.type.__atom_type);
            }
        }

        pub fn extensionData(uri: []const u8) ?*anyopaque {
            if (std.mem.eql(u8, uri, lv2.c.LV2_STATE__interface)) {
                const S = struct {
                    var iface = lv2.c.LV2_State_Interface{
                        .save = Self.save,
                        .restore = Self.restore
                    };
                };
                //Self.iface.save = Self.save;
                //Self.iface.restore = Self.restore;
                //var state = lv2.c.LV2_State_Interface{
                    //.save = Self.save,
                    //.restore = Self.restore
                //};
                return @ptrCast(&(S.iface));
            } else return null;
        }

        pub fn setParameter(self: *Self, field_urid: lv2.urid.URID, value: *lv2.atom.Atom) void {
            inline for (std.meta.fields(StateMap(State))) |s| {
                if (@field(self.state_urid_map, s.name) == field_urid) {
                    const to = *@TypeOf(@field(self.state, s.name));
                    @field(self.state, s.name) = @as(to, @ptrCast(@alignCast(value))).*;
                    return;
                }
            }
            @panic("Bad!!!");
        }

        // State save method.
        // This is used in the usual way when called by the host to save plugin state,
        // but also internally for writing messages in the audio thread by passing a
        // "store" function which actually writes the description to the forge.
        pub fn save (handle: lv2.c.LV2_Handle, store: lv2.c.LV2_State_Store_Function, state_handle: lv2.c.LV2_State_Handle, flags: u32, features: [*c]const [*c]const lv2.c.LV2_Feature) callconv(.c) lv2.c.LV2_State_Status {
            if (store == null) return 0;

            const plug_ptr : *PluginHandle = @ptrCast(@alignCast(handle));
            const state_parent_ptr : *Self = &(plug_ptr.*.state_manager);
            //var map_path = lv2.getFeatureData(@as(*const []lv2.c.LV2_Feature, features).*, lv2.c.LV2_STATE__mapPath).?;

            _ = flags;
            _ = features;

            var status = @as(lv2.c.LV2_State_Status, 0);

            inline for (std.meta.fields(State)) |field| {
                const key = @field(state_parent_ptr.state_urid_map, field.name);
                const kind = @field(state_parent_ptr.state_type_map, field.name);
                var value = @field(state_parent_ptr.state, field.name);

                status = store.?(
                    state_handle,
                    key,
                    @ptrFromInt(@intFromPtr(&value) + @sizeOf(lv2.atom.Atom)),
                    value.atom.size,
                    kind,
                    lv2.c.LV2_STATE_IS_POD | lv2.c.LV2_STATE_IS_PORTABLE
                );
            }

            return status;
        }

        pub fn restore (handle: lv2.c.LV2_Handle, retrieve: lv2.c.LV2_State_Retrieve_Function, state_handle: lv2.c.LV2_State_Handle, flags: u32, features: [*c]const [*c]const lv2.c.LV2_Feature) callconv(.c) lv2.c.LV2_State_Status {
            const plug_ptr : *PluginHandle = @ptrCast(@alignCast(handle));
            const state_parent_ptr : *Self = &(plug_ptr.*.state_manager);

            var status : lv2.c.LV2_State_Status = 0;

            _ = flags;
            _ = features;

            inline for (std.meta.fields(State)) |field| {
                const key = @field(state_parent_ptr.state_urid_map, field.name);

                const field_name = field.name;
                _ = field_name;

                var vsize: usize = 0;
                var vtype: u32  = 0;
                var vflags: u32 = 0;

                if (retrieve.?(state_handle, key, &vsize, &vtype, &vflags)) |v| {
                    const to = @TypeOf(@field(state_parent_ptr.state, field.name).body);
                    const atm : *const to = @ptrCast(@alignCast(v));
                    @field(state_parent_ptr.state, field.name).body = atm.*;
                    @field(state_parent_ptr.state, field.name).atom.size = std.math.cast(lv2.urid.URID, vsize) orelse 0;
                    @field(state_parent_ptr.state, field.name).atom.kind = vtype;
                }
                else status = 4;
            }

            return status;
        }
    };
}
