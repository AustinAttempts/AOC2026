const std = @import("std");
const aoc = @import("aoc.zig");
const Day02 = @This();

const SIZE: usize = 6;
const ROYGBV: [SIZE]u8 = .{ 'r', 'o', 'y', 'g', 'b', 'v' };

allocator: std.mem.Allocator,
color_cnt: [SIZE]usize = .{ 0, 0, 0, 0, 0, 0 },
directions_buf: []u8,
max_directions_buf: []u8,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day02 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );

    return Day02{
        .allocator = allocator,
        .directions_buf = file_contents,
        .max_directions_buf = try allocator.alloc(u8, file_contents.len),
    };
}

pub fn deinit(self: *Day02) void {
    self.allocator.free(self.directions_buf);
    self.allocator.free(self.max_directions_buf);
}

fn cntSteps(directions: []u8) usize {
    var steps: usize = 0;
    var circ_buf_head: usize = 0;
    for (directions) |c| {
        steps += 1;
        circ_buf_head += 1;
        circ_buf_head %= SIZE;
        while (c != ROYGBV[circ_buf_head]) {
            steps += 1;
            circ_buf_head += 1;
            circ_buf_head %= SIZE;
        }
    }

    return steps;
}

fn part1(self: *Day02) usize {
    return cntSteps(self.directions_buf);
}

fn cntColors(self: *Day02) void {
    for (self.directions_buf) |c| {
        const index: usize = switch (c) {
            'r' => 0,
            'o' => 1,
            'y' => 2,
            'g' => 3,
            'b' => 4,
            'v' => 5,
            else => return, // should never reach
        };
        self.color_cnt[index] += 1;
    }
}

/// Longest path from r,o,y,g,b,v would be r,v,b,g,y,o
fn buildMaxDirerctions(self: *Day02) void {
    for (0..self.max_directions_buf.len) |i| {
        if (self.color_cnt[0] != 0) { // r
            self.max_directions_buf[i] = 'r';
            self.color_cnt[0] -= 1;
        } else if (self.color_cnt[5] != 0) { // v
            self.max_directions_buf[i] = 'v';
            self.color_cnt[5] -= 1;
        } else if (self.color_cnt[4] != 0) { // b
            self.max_directions_buf[i] = 'b';
            self.color_cnt[4] -= 1;
        } else if (self.color_cnt[3] != 0) { // g
            self.max_directions_buf[i] = 'g';
            self.color_cnt[3] -= 1;
        } else if (self.color_cnt[2] != 0) { // y
            self.max_directions_buf[i] = 'y';
            self.color_cnt[2] -= 1;
        } else { // o
            self.max_directions_buf[i] = 'o';
            self.color_cnt[1] -= 1;
        }
    }
}

fn part2(self: *Day02) usize {
    self.cntColors();
    self.buildMaxDirerctions();
    return cntSteps(self.max_directions_buf);
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day02) !Answer {
    return .{ .part1 = self.part1(), .part2 = self.part2() };
}

test "Day 02: part 1.1" {
    var day02 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day02/2026_02_01.txt",
    );
    defer day02.deinit();
    try std.testing.expectEqual(16, day02.part1());
}

test "Day 02: part 1.2" {
    var day02 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day02/2026_02_02.txt",
    );
    defer day02.deinit();
    try std.testing.expectEqual(11, day02.part1());
}

test "Day 02: part 1.3" {
    var day02 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day02/2026_02_03.txt",
    );
    defer day02.deinit();
    try std.testing.expectEqual(30, day02.part1());
}

test "Day 02: part 1.4" {
    var day02 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day02/2026_02_04.txt",
    );
    defer day02.deinit();
    try std.testing.expectEqual(35, day02.part1());
}

test "Day 02: part 2.1" {
    var day02 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day02/2026_02_05.txt",
    );
    defer day02.deinit();

    // New path should be: "rrbbyy"
    try std.testing.expectEqual(32, day02.part2());
}

test "Day 02: part 2.2" {
    var day02 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day02/2026_02_06.txt",
    );
    defer day02.deinit();

    // New path should be: "rvvvbg"
    try std.testing.expectEqual(33, day02.part2());
}

test "Day 02: part 2.3" {
    var day02 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day02/2026_02_07.txt",
    );
    defer day02.deinit();

    try std.testing.expectEqual(55, day02.part2());
}

test "Day 02: part 2.4" {
    var day02 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day02/2026_02_08.txt",
    );
    defer day02.deinit();

    try std.testing.expectEqual(103, day02.part2());
}
