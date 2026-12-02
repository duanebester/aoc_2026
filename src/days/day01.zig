const std = @import("std");
const Io = std.Io;

pub fn solve(gpa: std.mem.Allocator) !void {
    const data = @embedFile("../inputs/day01.txt");

    var nums: std.ArrayList(i32) = .empty;
    defer nums.deinit(gpa);

    var it = std.mem.tokenizeAny(u8, data, " \r\n");
    while (it.next()) |line| {
        if (line.len == 0) continue;
        const n = try std.fmt.parseInt(i32, line, 10);
        try nums.append(gpa, n);
    }

    const common_ids = try get_k_common_most_least(gpa, nums.items, 3);
    defer gpa.free(common_ids[0]);
    defer gpa.free(common_ids[1]);

    const most_common_multiplied = multiply_all(common_ids[0]);
    std.debug.print("most_common_multiplied: {d}\n", .{most_common_multiplied});

    const least_common_multiplied = multiply_all(common_ids[1]);
    std.debug.print("least_common_multiplied: {d}\n", .{least_common_multiplied});
}

fn get_counts(gpa: std.mem.Allocator, numbers: []const i32) !std.AutoArrayHashMapUnmanaged(i32, usize) {
    var counts: std.AutoArrayHashMapUnmanaged(i32, usize) = .empty;

    for (numbers) |number| {
        const gop = try counts.getOrPut(gpa, number);
        if (!gop.found_existing) {
            gop.value_ptr.* = 1;
        } else {
            gop.value_ptr.* += 1;
        }
    }

    const SortCtx = struct {
        values: []const usize,
        pub fn lessThan(ctx: @This(), a_index: usize, b_index: usize) bool {
            return ctx.values[a_index] > ctx.values[b_index];
        }
    };

    counts.sort(SortCtx{ .values = counts.values() });
    return counts;
}

fn get_k_common_most_least(gpa: std.mem.Allocator, numbers: []const i32, k: usize) !struct { []i32, []i32 } {
    var counts = try get_counts(gpa, numbers);
    defer counts.deinit(gpa);

    const n = @min(k, counts.count());
    const keys = counts.keys();
    const most_common = try gpa.dupe(i32, counts.keys()[0..n]);
    const least_common = try gpa.dupe(i32, keys[keys.len - n ..]);
    return .{ most_common, least_common };
}

fn multiply_all(numbers: []const i32) usize {
    var result: usize = 1;
    for (numbers) |number| {
        result *= @as(usize, @intCast(number));
    }
    return result;
}

test "basic functionality" {
    const gpa = std.testing.allocator;
    const nums = [_]i32{ 57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76 };
    const common_ids = try get_k_common_most_least(gpa, &nums, 3);
    defer gpa.free(common_ids[0]);
    defer gpa.free(common_ids[1]);
    const most_common_multiplied = multiply_all(common_ids[0]);
    try std.testing.expectEqual(186276, most_common_multiplied);
    const least_common_multiplied = multiply_all(common_ids[1]);
    try std.testing.expectEqual(193050, least_common_multiplied);
}
