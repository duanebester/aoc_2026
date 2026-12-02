const std = @import("std");

pub const RingBuffer = struct {
    items: []const u8,
    index: usize = 0,

    pub fn next(self: *RingBuffer) u8 {
        self.index += 1;
        if (self.index == self.items.len) self.index = 0;
        const item: u8 = self.items[self.index];
        return item;
    }
};

test "ring buffer" {
    const waypoints = [6]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };
    var rb = RingBuffer{
        .items = &waypoints,
    };
    var point: u8 = rb.next();
    for (0..5) |_| {
        point = rb.next();
    }
    try std.testing.expectEqual('r', point);
}
