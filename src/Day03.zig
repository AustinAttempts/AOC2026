const std = @import("std");
const aoc = @import("aoc.zig");
const Day03 = @This();

const tree: u8 = '#';

allocator: std.mem.Allocator,
map: []const u8,
width: usize,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day03 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(file_contents);

    // First pass: count the map characters and find the width
    var len: usize = 0;
    var width: usize = 0;
    for (file_contents) |c| {
        if (c == '\n') {
            if (width == 0) width = len; // first line break ends row one
        } else {
            len += 1;
        }
    }

    // Second pass: copy everything except the line breaks
    const map = try allocator.alloc(u8, len);
    var i: usize = 0;
    for (file_contents) |c| {
        if (c == '\n' or c == '\r') continue;
        map[i] = c;
        i += 1;
    }

    return .{ .allocator = allocator, .map = map, .width = width };
}

pub fn deinit(self: *Day03) void {
    self.allocator.free(self.map);
}

// index = (row * width) + col
// row = index / width (integer division)
// col = index % width (remainder)
// width = total number of columns

/// Do not need to have checks for Tree1 and Tree2 but leaving it for now
fn isSquare(self: *Day03, index: usize, gap: usize) bool {
    const tree2index = index + gap; // right
    const tree3index = index + gap * self.width; // down
    const tree4index = index + gap * self.width + gap; // down and right

    if (tree2index >= self.map.len) {
        return false;
    } else if (tree3index >= self.map.len) {
        return false;
    } else if (tree4index >= self.map.len) {
        return false;
    }

    if (self.map[index] == tree and self.map[tree2index] == tree and self.map[tree3index] == tree and self.map[tree4index] == tree) {
        return true;
    }
    return false;
}

fn squaresFromTree(self: *Day03, index: usize) usize {
    const curr_row = index / self.width;
    var i = index + 1;
    var row = i / self.width;

    var squares: usize = 0;

    // Search row for more trees
    while (row == curr_row and i < self.map.len) {
        // tree found in same row
        if (self.map[i] == tree) {
            if (self.isSquare(index, i - index)) {
                squares += 1;
            }
        }
        i += 1;
        row = i / self.width;
    }
    return squares;
}

fn part1(self: *Day03) usize {
    var treesCnt: usize = 0;
    for (self.map, 0..) |c, i| { // iterate through map
        if (c == tree) {
            treesCnt += self.squaresFromTree(i);
        }
    }
    return treesCnt;
}

pub const Slope = struct {
    d_col: i32,
    d_row: i32,
};

/// check every tree after inital index
fn rotatedSquaresFromTree(self: *Day03, index: usize) usize {
    var squares: usize = 0;
    for (index + 1..self.map.len) |i| {
        if (self.map[i] == tree) {
            const slope = self.treeSlope(index, i);
            if (slope.d_col <= 0 or slope.d_row < 0) continue;
            if (self.isRotatedSquare(index, slope)) {
                squares += 1;
            }
        }
    }
    return squares;
}

/// Calcualte the slope between 2 points
fn treeSlope(self: *Day03, start_index: usize, stop_index: usize) Slope {
    const start_row: usize = start_index / self.width;
    const start_col: usize = start_index % self.width;
    const stop_row: usize = stop_index / self.width;
    const stop_col: usize = stop_index % self.width;

    const d_col: i32 = @as(i32, @intCast(stop_col)) - @as(i32, @intCast(start_col));
    const d_row: i32 = @as(i32, @intCast(stop_row)) - @as(i32, @intCast(start_row));

    return Slope{ .d_col = d_col, .d_row = d_row };
}

/// Only calculates squares rotated clockwise
/// start tree --> tree 2 = d_row, d_col
/// tree 2 --> tree 3 = d_col , -d_row
/// tree 3 --> tree 4 = -d_row, -d_col
/// tree 4 --> start tree = -d_col, d_row
fn isRotatedSquare(self: *Day03, start_index: usize, slope: Slope) bool {
    const width: i32 = @intCast(self.width);
    const start: i32 = @intCast(start_index);
    const tree2: i32 = start + (slope.d_row * width) + slope.d_col; // should be the tree that provided the slope (dont need to check)
    const tree3: i32 = tree2 + (slope.d_col * width) - slope.d_row; // rotate 90 deg
    const tree4: i32 = tree3 - (slope.d_row * width) - slope.d_col; // rotate 90 deg

    // Check bounds
    if (tree2 < 0 or tree3 < 0 or tree4 < 0) {
        return false;
    } else if (tree2 >= self.map.len or tree3 >= self.map.len or tree4 >= self.map.len) {
        return false;
    }

    const start_col: i32 = @intCast(start_index % self.width);
    const col3 = start_col + slope.d_col - slope.d_row;
    const col4 = start_col - slope.d_row;
    // Check column wrapping
    if (col3 < 0 or col3 >= width or col4 < 0 or col4 >= width) {
        return false;
    }

    // check trees
    if (self.map[@intCast(tree2)] == tree and self.map[@intCast(tree3)] == tree and self.map[@intCast(tree4)] == tree) {
        return true;
    }

    return false;
}

fn part2(self: *Day03) usize {
    var rotatedTreesCnt: usize = 0;
    for (self.map, 0..) |c, i| {
        if (c == tree) {
            rotatedTreesCnt += self.rotatedSquaresFromTree(i);
        }
    }
    return rotatedTreesCnt;
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day03) !Answer {
    return .{ .part1 = self.part1(), .part2 = self.part2() };
}

test "Day 03: part 1" {
    // One Square Maps
    var day03_1 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_01.txt");
    defer day03_1.deinit();
    var day03_2 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_02.txt");
    defer day03_2.deinit();
    var day03_3 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_03.txt");
    defer day03_3.deinit();
    var day03_4 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_04.txt");
    defer day03_4.deinit();

    try std.testing.expectEqual(1, day03_1.part1());
    try std.testing.expectEqual(1, day03_2.part1());
    try std.testing.expectEqual(1, day03_3.part1());
    try std.testing.expectEqual(1, day03_4.part1());

    // Two Square Maps
    var day03_5 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_05.txt");
    defer day03_5.deinit();
    var day03_6 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_06.txt");
    defer day03_6.deinit();
    var day03_7 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_07.txt");
    defer day03_7.deinit();
    var day03_8 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_08.txt");
    defer day03_8.deinit();

    try std.testing.expectEqual(2, day03_5.part1());
    try std.testing.expectEqual(2, day03_6.part1());
    try std.testing.expectEqual(2, day03_7.part1());
    try std.testing.expectEqual(2, day03_8.part1());

    // Five Square Map
    var day03_9 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_09.txt");
    defer day03_9.deinit();

    try std.testing.expectEqual(5, day03_9.part1());

    // 30 Square Map
    var day03_10 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_10.txt");
    defer day03_10.deinit();

    try std.testing.expectEqual(30, day03_10.part1());
}

test "Day 03: part 2" {
    // One Square Maps
    var day03_1 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_11.txt");
    defer day03_1.deinit();
    var day03_2 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_12.txt");
    defer day03_2.deinit();
    var day03_3 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_13.txt");
    defer day03_3.deinit();
    var day03_4 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_14.txt");
    defer day03_4.deinit();

    try std.testing.expectEqual(1, day03_1.part2());
    try std.testing.expectEqual(1, day03_2.part2());
    try std.testing.expectEqual(1, day03_3.part2());
    try std.testing.expectEqual(1, day03_4.part2());

    // Six Square Maps
    var day03_5 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_15.txt");
    defer day03_5.deinit();
    var day03_6 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_16.txt");
    defer day03_6.deinit();

    try std.testing.expectEqual(6, day03_5.part2());
    try std.testing.expectEqual(6, day03_6.part2());

    // Five Square Map
    var day03_7 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_17.txt");
    defer day03_7.deinit();

    try std.testing.expectEqual(5, day03_7.part2());

    // 196 Square Map
    var day03_8 = try init(std.testing.io, std.testing.allocator, "tests/day03/2026_03_18.txt");
    defer day03_8.deinit();

    try std.testing.expectEqual(196, day03_8.part2());
}
