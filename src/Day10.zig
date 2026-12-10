const std = @import("std");
const aoc = @import("aoc.zig");
const Day10 = @This();

allocator: std.mem.Allocator,
contents: []u8,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day10 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );

    return Day10{
        .allocator = allocator,
        .contents = file_contents,
    };
}

pub fn deinit(self: *Day10) void {
    self.allocator.free(self.contents);
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day10) !Answer {
    _ = self;
    return .{ .part1 = null, .part2 = null };
}

fn part1(self: *Day10) !usize {
    _ = self;
    return 0;
}

test "Day 10: Part 1" {
    var day10 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day10/2026_10.txt",
    );
    defer day10.deinit();
    try std.testing.expectEqual(48384, try day10.part1());
}
