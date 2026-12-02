const std = @import("std");
const Io = std.Io;

const utils = @import("utils");
const CyclicIterator = utils.CyclicIterator;

pub fn solve(gpa: std.mem.Allocator) !void {
    const data = @embedFile("../inputs/day02.txt");
    const data2 = try gpa.dupe(u8, data);
    defer gpa.free(data2);
    const path = data[0 .. data2.len - 1]; // rm '\n' from end of data

    const traveled = find_distance_traveled(path);
    std.debug.print("traveled: {d}\n", .{traveled});

    const rearranged = try rearrange(gpa, path);
    defer gpa.free(rearranged);
    const rearranged_traveled = find_distance_traveled(rearranged);
    std.debug.print("rearrange traveled: {d}\n", .{rearranged_traveled});
}

fn find_distance_traveled(path: []const u8) usize {
    const waypoints = [6]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };
    var iter = CyclicIterator{
        .items = &waypoints,
    };
    var count: usize = 0;
    for (path) |waypoint| {
        while (iter.next() != waypoint) {
            count += 1;
        }
        count += 1;
    }
    return count;
}

fn rearrange(gpa: std.mem.Allocator, path: []const u8) ![]const u8 {
    var positions = std.AutoHashMap(u8, usize).init(gpa);
    defer positions.deinit();

    // try positions.put('r', 0);
    try positions.put('o', 1);
    try positions.put('y', 2);
    try positions.put('g', 3);
    try positions.put('b', 4);
    try positions.put('v', 5);
    try positions.put('r', 6);

    const SortCtx = struct {
        positions: std.AutoHashMap(u8, usize),
        pub fn lessThan(ctx: @This(), lhs: u8, rhs: u8) bool {
            return ctx.positions.get(lhs).? > ctx.positions.get(rhs).?;
        }
    };

    const sort_ctx = SortCtx{ .positions = positions };
    const sorted = try gpa.dupe(u8, path);
    std.mem.sort(u8, sorted, sort_ctx, SortCtx.lessThan);
    return sorted;
}

test "basic functionality 1" {
    const path = "vvvvvv";
    const traveled: usize = find_distance_traveled(path);
    try std.testing.expectEqual(35, traveled);
}

test "basic functionality 2" {
    const path = "vbgyor";
    const traveled: usize = find_distance_traveled(path);
    try std.testing.expectEqual(30, traveled);
}

test "basic functionality 3" {
    const path = "roygbv";
    const traveled: usize = find_distance_traveled(path);
    try std.testing.expectEqual(11, traveled);
}

test "re-arrange 1" {
    const path = "rybryb";
    const gpa = std.testing.allocator;
    const rearranged = try rearrange(gpa, path);
    defer gpa.free(rearranged);
    try std.testing.expectEqualStrings("rrbbyy", rearranged);
    const traveled: usize = find_distance_traveled(rearranged);
    try std.testing.expectEqual(32, traveled);
}

test "re-arrange 2" {
    const path = "vrvbvg";
    const gpa = std.testing.allocator;
    const rearranged = try rearrange(gpa, path);
    defer gpa.free(rearranged);
    try std.testing.expectEqualStrings("rvvvbg", rearranged);
    const traveled: usize = find_distance_traveled(rearranged);
    try std.testing.expectEqual(33, traveled);
}
