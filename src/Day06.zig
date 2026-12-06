const std = @import("std");
const aoc = @import("aoc.zig");
const Day06 = @This();

allocator: std.mem.Allocator,
contents: []u8,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day06 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );

    return Day06{ .allocator = allocator, .contents = file_contents };
}

pub fn deinit(self: *Day06) void {
    self.allocator.free(self.contents);
}

fn part1(self: *Day06) usize {
    _ = self;
    return 0;
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day06) !Answer {
    _ = self;
    return .{ .part1 = null, .part2 = null };
}

test "Day 06: part 1" {
    var day06 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day06/2026_06.txt",
    );
    defer day06.deinit();

    try std.testing.expectEqual(6, day06.part1());
}
