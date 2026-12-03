const std = @import("std");
const aoc = @import("aoc.zig");
const Day03 = @This();

const tree: u8 = '#';

allocator: std.mem.Allocator,
grid: []u8,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day03 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );

    return Day03{ .allocator = allocator, .grid = file_contents };
}

pub fn deinit(self: *Day03) void {
    self.allocator.free(self.grid);
}

fn part1(self: *Day03) usize {
    _ = self;
    return 0;
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day03) !Answer {
    return .{ .part1 = self.part1(), .part2 = null };
}

test "Day 03: part 1" {
    // One Tree Maps
    var day03_1 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_01.txt");
    defer day03_1.deinit();
    var day03_2 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_02.txt");
    defer day03_2.deinit();
    var day03_3 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_02.txt");
    defer day03_3.deinit();
    var day03_4 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_02.txt");
    defer day03_4.deinit();

    try std.testing.expectEqual(1, day03_1.part1());
    try std.testing.expectEqual(1, day03_2.part1());
    try std.testing.expectEqual(1, day03_3.part1());
    try std.testing.expectEqual(1, day03_4.part1());

    // Two Tree Maps
    var day03_5 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_01.txt");
    defer day03_5.deinit();
    var day03_6 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_02.txt");
    defer day03_6.deinit();
    var day03_7 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_02.txt");
    defer day03_7.deinit();
    var day03_8 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_02.txt");
    defer day03_8.deinit();

    try std.testing.expectEqual(1, day03_5.part1());
    try std.testing.expectEqual(1, day03_6.part1());
    try std.testing.expectEqual(1, day03_7.part1());
    try std.testing.expectEqual(1, day03_8.part1());

    // Five Tree Map
    var day03_9 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_01.txt");
    defer day03_9.deinit();

    try std.testing.expectEqual(5, day03_9.part1());

    // 30 Tree Map
    var day03_10 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_01.txt");
    defer day03_10.deinit();

    try std.testing.expectEqual(30, day03_10.part1());
}
