const std = @import("std");
const aoc = @import("aoc.zig");
const Day04 = @This();

allocator: std.mem.Allocator,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day04 {
    _ = io;
    _ = path;
    return Day04{ .allocator = allocator };
}

pub fn deinit(self: *Day04) void {
    _ = self;
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day04) !Answer {
    _ = self;
    return .{ .part1 = null, .part2 = null };
}

fn part1(self: *Day04) usize {
    _ = self;
    return 0;
}

test "Day 04: part 1" {
    var day04_1 = try init(std.testing.io, std.testing.allocator, "tests/day04/2026_04.txt");
    defer day04_1.deinit();

    try std.testing.expectEqual(1, day04_1.part1());
}
