const std = @import("std");

pub const CyclicIterator = struct {
    items: []const u8,
    index: usize = 0,

    pub fn next(self: *CyclicIterator) u8 {
        std.debug.assert(self.items.len > 0);
        self.index += 1;
        if (self.index == self.items.len) self.index = 0;
        const item: u8 = self.items[self.index];
        return item;
    }
};

test "cyclic iterator" {
    const waypoints = [6]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };
    var iter = CyclicIterator{
        .items = &waypoints,
    };
    var point: u8 = iter.next();
    try std.testing.expectEqual('o', point);
    for (0..5) |_| {
        point = iter.next();
    }
    try std.testing.expectEqual('r', point);
}
