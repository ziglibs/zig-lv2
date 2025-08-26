const c = @import("c.zig").headers;

pub const URID = u32;

pub const MapHandle = ?*anyopaque;
pub const UnmapHandle = ?*anyopaque;

pub const URIDMap = extern struct {
    const Self = @This();

    handle: MapHandle,
    map_: ?*const fn (MapHandle, [*c]const u8) callconv(.c) URID,

    pub fn fromData(data: *anyopaque) *Self {
        return @ptrCast(@alignCast(data));
    }

    pub fn toURI() []const u8 {
        return "http://lv2plug.in/ns/ext/urid#map";
    }

    pub fn map(self: Self, uri: []const u8) u32 {
        return self.map_.?(self.handle, @ptrCast(uri));
    }
};

pub const URIDUnmap = extern struct {
    const Self = @This();

    handle: UnmapHandle,
    unmap_: ?*fn (UnmapHandle, URID) callconv(.c) [*c]const u8,

    pub fn fromData(data: *anyopaque) *Self {
        return @ptrCast(@alignCast(data));
    }

    pub fn toURI() []const u8 {
        return "http://lv2plug.in/ns/ext/urid#unmap";
    }

    pub fn unmap(self: Self, mapped: u32) []const u8 {
        return self.unmap_.?(self.handle, mapped);        
    }
};
