const std = @import("std");
const aoc = @import("aoc.zig");
const Day05 = @This();

allocator: std.mem.Allocator,
contents: []u8,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day05 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );

    return Day05{ .allocator = allocator, .contents = file_contents };
}

pub fn deinit(self: *Day05) void {
    self.allocator.free(self.contents);
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day05) !Answer {
    _ = self;
    return .{ .part1 = null, .part2 = null };
}

fn part1(self: *Day05) usize {
    _ = self;
    return 0;
}

test "Day 05: part 1" {
    var day05 = try init(std.testing.io, std.testing.allocator, "tests/day05/2026_05.txt");
    defer day05.deinit();

    try std.testing.expectEqual(4268, try day05.part1());
}
