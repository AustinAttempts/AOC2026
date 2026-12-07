const std = @import("std");
const aoc = @import("aoc.zig");
const Day07 = @This();

const Point = struct { x: i64, y: i64 };

allocator: std.mem.Allocator,
contents: []u8,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day07 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );

    return Day07{
        .allocator = allocator,
        .contents = file_contents,
    };
}

pub fn deinit(self: *Day07) void {
    self.allocator.free(self.contents);
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day07) !Answer {
    _ = self;
    return .{ .part1 = null, .part2 = null };
}

fn part1(self: *Day07, target: []const u8) Point {
    _ = self;
    _ = target;

    return Point{ 0, 0 };
}

test "Day 07: Part 1" {
    var day07 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day07/2026_07.txt",
    );
    defer day07.deinit();

    try std.testing.expectEqual(Point{ 10185, 13797 }, try day07.part1());
}
