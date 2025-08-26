const c = @import("c.zig").headers;
const std = @import("std");

pub const Logger = struct {
    logger_internal: c.LV2_Log_Logger,

    pub fn applyData(self: @This(), data: *anyopaque) void {
        self.logger_internal.log = @ptrCast(data);
    }
};

pub const Features = struct {
    const Self = @This();

    //features: []const c.LV2_Feature,
    features: [*:null]const? *const c.LV2_Feature,

    pub fn init(features: [*c]const [*c]const c.LV2_Feature) Self {
        return Self{
            //.features = @as(*const[]c.LV2_Feature, @ptrCast(features)).*
            .features = @ptrCast(features)
        };
    }

    pub fn query(self: Self, comptime T: type) ?*T {
        return queryFeature(self.features, T);
    }
};

pub fn getFeatureData(features: [*:null]const? *const c.LV2_Feature, uri: []const u8) ?*anyopaque {
    
    //for (features) |filled_feat| {
        //if (filled_feat.URI != null and std.mem.eql(u8, uri, std.mem.span(filled_feat.URI))) {
            //if (filled_feat.data) |dd| return dd;
        //}
    //}

    var idx : usize = 0;
    while( features[idx] != null ) {
        if (features[idx]) |filled_feat| {
            if (filled_feat.*.URI != null and std.mem.eql(u8, uri, std.mem.span(filled_feat.*.URI))) {
                if (filled_feat.*.data) |dd| return dd;
            }
        }
        idx += 1;
    }

    return null;
}

pub fn queryFeature(features: [*:null]const? *const c.LV2_Feature, comptime T: type) ?*T {
    return @field(T, "fromData")(getFeatureData(features, @field(T, "toURI")()) orelse return null);
}
