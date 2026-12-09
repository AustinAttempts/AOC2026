const std = @import("std");
const aoc = @import("aoc.zig");
const Day09 = @This();

const Direction = enum { UP, DOWN, LEFT, RIGHT };

const goodWires = "|-F7LJ";

allocator: std.mem.Allocator,
contents: []u8, // i = y * width + x
width: usize,
height: usize,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day09 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(file_contents);

    var contents_builder: std.ArrayList(u8) = .empty;
    defer contents_builder.deinit(allocator);

    var height: usize = 0;
    var lines = std.mem.splitScalar(u8, file_contents, '\n');
    while (lines.next()) |line| : (height += 1) {
        if (line.len == 0) {
            height -= 1;
            continue;
        }

        try contents_builder.appendSlice(allocator, line);
    }

    const contents = try contents_builder.toOwnedSlice(allocator);
    const width = try std.math.divExact(usize, contents.len, height);

    return Day09{
        .allocator = allocator,
        .contents = contents,
        .height = height,
        .width = width,
    };
}

pub fn deinit(self: *Day09) void {
    self.allocator.free(self.contents);
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day09) !Answer {
    return .{ .part1 = try self.part1(), .part2 = null };
}

/// return the char in the direction away from i or null if its off the board.
fn getNeighborByDir(self: *Day09, i: usize, dir: Direction) !?u8 {
    const x = i % self.width;
    const y = try std.math.divFloor(usize, i, self.width);

    switch (dir) {
        Direction.UP => {
            if (y == 0) return null; // top border
            return self.contents[(y - 1) * self.width + x];
        },
        Direction.DOWN => {
            if (y == self.height - 1) return null; // bottom border
            return self.contents[(y + 1) * self.width + x];
        },
        Direction.LEFT => {
            if (x == 0) return null; // left border
            return self.contents[y * self.width + (x - 1)];
        },
        Direction.RIGHT => {
            if (x == self.width - 1) return null; // right border
            return self.contents[y * self.width + (x + 1)];
        },
    }
}

/// Removes every char in popTargets from wires in place.
/// Returns the shortened slice (same backing memory).
fn popWires(wires: []u8, popTargets: []const u8) []u8 {
    var w: usize = 0;
    for (wires) |c| {
        if (std.mem.indexOfScalar(u8, popTargets, c) == null) {
            wires[w] = c;
            w += 1;
        }
    }
    return wires[0..w];
}

/// Repair board by replacing '.' with the wire when only 1 wire option could
/// ever be there.
fn partialRepair(self: *Day09) !void {
    var changed = true;

    while (changed) {
        changed = false;
        for (self.contents, 0..) |c, i| {
            if (c != '.') continue; // Only replace damaged wires

            const up = try self.getNeighborByDir(i, Direction.UP);
            const down = try self.getNeighborByDir(i, Direction.DOWN);
            const left = try self.getNeighborByDir(i, Direction.LEFT);
            const right = try self.getNeighborByDir(i, Direction.RIGHT);

            var buf = goodWires.*;
            var validWires: []u8 = &buf;

            // No wire can connect above (|,J,L)
            if (up == null or up.? == '#' or up.? == '-' or up.? == 'J' or up.? == 'L') {
                validWires = popWires(validWires, "|JL");
            }

            // No wire can connect down (|,F,7)
            if (down == null or down.? == '#' or down.? == '-' or down.? == 'F' or down.? == '7') {
                validWires = popWires(validWires, "|F7");
            }

            // No wire can connect left (-,J,7)
            if (left == null or left.? == '#' or left.? == '|' or left.? == 'J' or left.? == '7') {
                validWires = popWires(validWires, "-J7");
            }

            // No wire can connect right (-,F,L)
            if (right == null or right.? == '#' or right.? == '|' or right.? == 'F' or right.? == 'L') {
                validWires = popWires(validWires, "-FL");
            }

            if (validWires.len == 1) {
                self.contents[i] = validWires[0];
                changed = true;
                continue;
            } else if (validWires.len == 0) {
                return error.InvalidLocation;
            }

            // Check if an up connection is forced
            if (up) |u| {
                if (u == '|' or u == '7' or u == 'F') { // top connection found
                    if (down) |d| {
                        if (d == '|' or d == 'J' or d == 'L') { // '|' required
                            self.contents[i] = '|';
                            changed = true;
                            continue;
                        }
                    }
                    if (left) |l| {
                        if (l == '-' or l == 'L' or l == 'F') { // 'J' required
                            self.contents[i] = 'J';
                            changed = true;
                            continue;
                        }
                    }
                    if (right) |r| {
                        if (r == '-' or r == 'J' or r == '7') { // 'L' required
                            self.contents[i] = 'L';
                            changed = true;
                            continue;
                        }
                    }
                }
            }

            // Check if a down connection is forced
            if (down) |d| {
                if (d == '|' or d == 'L' or d == 'J') { // down connection found
                    if (right) |r| {
                        if (r == '-' or r == 'J' or r == '7') { // 'F' required
                            self.contents[i] = 'F';
                            changed = true;
                            continue;
                        }
                    }
                    if (left) |l| {
                        if (l == '-' or l == 'L' or l == 'F') { // '7' required
                            self.contents[i] = '7';
                            changed = true;
                            continue;
                        }
                    }
                }
            }

            // Check if a left connccetion is forced
            if (left) |l| {
                if (l == '-' or l == 'L' or l == 'F') { // left connection found
                    if (right) |r| {
                        if (r == '-' or r == 'J' or r == '7') { // '-' required
                            self.contents[i] = '-';
                            changed = true;
                            continue;
                        }
                    }
                }
            }
        }
    }
}

/// Base values:
/// | takes 2 microseconds to print.
/// - takes 3 microseconds to print.
/// F takes 5 microseconds to print.
/// 7 takes 7 microseconds to print.
/// L takes 11 microseconds to print.
/// J takes 13 microseconds to print.
///
/// Factor values:
/// +1 for y distance from top.
/// +1000 for x distance from left.
/// factor = 1 + y + (1000 * x)
fn calcPrintTime(self: *Day09) !usize {
    var printTime_us: usize = 0;
    for (self.contents, 0..) |c, i| {
        if (c == '.' or c == '#') continue;

        const base_us: usize = switch (c) {
            '|' => 2,
            '-' => 3,
            'F' => 5,
            '7' => 7,
            'L' => 11,
            'J' => 13,
            else => return error.InvalidInput,
        };

        // x = i % width
        // y = i / width
        const x = i % self.width;
        const y = try std.math.divFloor(usize, i, self.width);
        const position_factor: usize = 1 + y + (1000 * x);
        printTime_us += (base_us * position_factor);
    }

    return printTime_us;
}

fn part1(self: *Day09) !usize {
    try self.partialRepair();
    return try self.calcPrintTime();
}

/// Should start from the same starting point as partial repair but the continue
/// past that.  The board is only fully repaired whenever every '.' is replaced
/// with a wire (-|7JFL)
fn fullRepair(self: *Day09) !usize {
    _ = self;
    return 0;
}

fn part2(self: *Day09) !usize {
    // try self.fullRepair();
    return try self.calcPrintTime();
}

test "Day 09: Part 1" {
    var day09_1 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day09/2026_09_01.txt",
    );
    defer day09_1.deinit();

    var day09_2 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day09/2026_09_02.txt",
    );
    defer day09_2.deinit();
    var day09_3 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day09/2026_09_03.txt",
    );
    defer day09_3.deinit();

    try std.testing.expectEqual(50104, try day09_1.part1());
    try std.testing.expectEqual(1853455, try day09_2.part1());
    try std.testing.expectEqual(290521, try day09_3.part1());
}

test "Day 09: Part 2" {
    var day09_1 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day09/2026_09_01.txt",
    );
    defer day09_1.deinit();

    var day09_2 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day09/2026_09_02.txt",
    );
    defer day09_2.deinit();
    var day09_3 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day09/2026_09_03.txt",
    );
    defer day09_3.deinit();

    try std.testing.expectEqual(50104, try day09_1.part2());
    try std.testing.expectEqual(2663193, try day09_2.part2());
    try std.testing.expectEqual(662985, try day09_3.part2());
}
