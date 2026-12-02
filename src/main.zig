const std = @import("std");
const Io = std.Io;

const day01 = @import("days/day01.zig");
const day02 = @import("days/day02.zig");

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    std.debug.print("--- day 01 ---\n", .{});
    try day01.solve(gpa);
    std.debug.print("--- day 02 ---\n", .{});
    try day02.solve(gpa);
}
