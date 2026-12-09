const std = @import("std");
const aoc = @import("aoc.zig");
const Day09 = @This();

allocator: std.mem.Allocator,
contents: []u8,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day09 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );

    return Day09{
        .allocator = allocator,
        .contents = file_contents,
    };
}

pub fn deinit(self: *Day09) void {
    self.allocator.free(self.contents);
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day09) !Answer {
    _ = self;

    return .{ .part1 = null, .part2 = null };
}

fn part1(self: *Day09) usize {
    _ = self;
    return 0;
}

test "Day 09: Part 1" {
    var day09_1 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day08/2026_09_01.txt",
    );
    defer day09_1.deinit();

    var day09_2 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day08/2026_09_02.txt",
    );
    defer day09_2.deinit();

    try std.testing.expectEqual(50104, day09_1.part1());
    try std.testing.expectEqual(1853455, day09_1.part1());
}
