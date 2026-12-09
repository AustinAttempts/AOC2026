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
    return .{ .part1 = try self.part1(), .part2 = try self.part2() };
}

/// return the char in the direction away from i or null if its off the board.
fn getNeighborByDir(self: *Day09, i: usize, dir: Direction) ?u8 {
    const n = self.getNeighborIndexByDir(i, dir) orelse return null;
    return self.contents[n];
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

fn constrain(valid: []u8, neighbor: ?u8, opensToMe: []const u8, opensToIt: []const u8, notOpensToIt: []const u8) []u8 {
    const n = neighbor orelse return popWires(valid, opensToIt); // out of bounds
    if (n == '.') return valid; // No new info
    if (std.mem.indexOfScalar(u8, opensToMe, n) != null) {
        return popWires(valid, notOpensToIt); // must connect
    }
    return popWires(valid, opensToIt); // can't connect
}

fn candidatesAt(self: *Day09, i: usize, buf: *[6]u8) []u8 {
    buf.* = goodWires.*;
    var valid: []u8 = buf;
    valid = constrain(valid, self.getNeighborByDir(i, .UP), "|F7", "|JL", "-F7");
    valid = constrain(valid, self.getNeighborByDir(i, .DOWN), "|JL", "|F7", "-JL");
    valid = constrain(valid, self.getNeighborByDir(i, .LEFT), "-FL", "-J7", "|FL");
    valid = constrain(valid, self.getNeighborByDir(i, .RIGHT), "-J7", "-FL", "|J7");
    return valid;
}

/// Repair board by replacing '.' with the wire when only 1 wire option could
/// ever be there.
fn partialRepair(self: *Day09) !void {
    var changed = true;

    while (changed) {
        changed = false;
        for (self.contents, 0..) |c, i| {
            if (c != '.') continue; // Only replace damaged wires

            var buf: [6]u8 = undefined;
            const valid = self.candidatesAt(i, &buf);
            switch (valid.len) {
                0 => return error.InvalidLocation, // dead end
                1 => {
                    self.contents[i] = valid[0]; // only one option
                    changed = true;
                },
                else => {}, // still ambiguous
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
        const y = i / self.width;
        const position_factor: usize = 1 + y + (1000 * x);
        printTime_us += (base_us * position_factor);
    }

    return printTime_us;
}

fn part1(self: *Day09) !usize {
    try self.partialRepair();
    return try self.calcPrintTime();
}

fn mostConstrained(self: *Day09) !?usize {
    var best: ?usize = null;
    var best_count: usize = std.math.maxInt(usize);

    for (self.contents, 0..) |c, i| {
        if (c != '.') continue;
        var buf: [6]u8 = undefined;
        const n = self.candidatesAt(i, &buf).len;
        if (n < best_count) {
            best = i;
            best_count = n;
            if (n == 2) break; // min possible
        }
    }

    return best;
}

fn getNeighborIndexByDir(self: *Day09, start: usize, dir: Direction) ?usize {
    const x = start % self.width;
    const y = start / self.width;

    switch (dir) {
        Direction.UP => {
            if (y == 0) return null; // top border
            return (y - 1) * self.width + x;
        },
        Direction.DOWN => {
            if (y == self.height - 1) return null; // bottom border
            return (y + 1) * self.width + x;
        },
        Direction.LEFT => {
            if (x == 0) return null; // left border
            return y * self.width + (x - 1);
        },
        Direction.RIGHT => {
            if (x == self.width - 1) return null; // right border
            return y * self.width + (x + 1);
        },
    }
}

/// returns the index of the snext link in the chain
fn nextAlongWire(self: *Day09, cur: usize, prev: usize) ?usize {
    var dest_a: ?usize = null;
    var dest_b: ?usize = null;
    switch (self.contents[cur]) {
        '-' => {
            // dest_a is left
            dest_a = self.getNeighborIndexByDir(cur, Direction.LEFT);
            // dest_b is right
            dest_b = self.getNeighborIndexByDir(cur, Direction.RIGHT);
        },
        '|' => {
            // dest_a is up
            dest_a = self.getNeighborIndexByDir(cur, Direction.UP);
            // dest_b is down
            dest_b = self.getNeighborIndexByDir(cur, Direction.DOWN);
        },
        '7' => {
            // dest_a is left
            dest_a = self.getNeighborIndexByDir(cur, Direction.LEFT);
            // dest_b is down
            dest_b = self.getNeighborIndexByDir(cur, Direction.DOWN);
        },
        'J' => {
            // dest_a is up
            dest_a = self.getNeighborIndexByDir(cur, Direction.UP);
            // dest_b is left
            dest_b = self.getNeighborIndexByDir(cur, Direction.LEFT);
        },
        'F' => {
            // dest_a is right
            dest_a = self.getNeighborIndexByDir(cur, Direction.RIGHT);
            // dest_b is down
            dest_b = self.getNeighborIndexByDir(cur, Direction.DOWN);
        },
        'L' => {
            // dest_a is up
            dest_a = self.getNeighborIndexByDir(cur, Direction.UP);
            // dest_b is right
            dest_b = self.getNeighborIndexByDir(cur, Direction.RIGHT);
        },
        else => {
            return null;
        },
    }

    if (dest_a == prev) {
        return dest_b;
    }
    return dest_a;
}

// valid boards have no '.' left and are 1 loop
fn isSingleCircuit(self: *Day09) bool {
    var total: usize = 0;
    for (goodWires) |c| {
        total += std.mem.count(u8, self.contents, &.{c});
    }

    const start = std.mem.findAny(u8, self.contents, goodWires).?;
    var prev: usize = start;
    var cur: usize = start;
    var steps: usize = 0;

    while (true) {
        const next = self.nextAlongWire(cur, prev);
        if (next == null) return false;
        prev = cur;
        cur = next.?;
        steps += 1;
        if (cur == start) break;
    }

    return steps == total;
}

/// true if some wires already form a closed loop.
fn hasClosedLoop(self: *Day09) !bool {
    const visited = try self.allocator.alloc(bool, self.contents.len);
    defer self.allocator.free(visited);
    @memset(visited, false);

    for (self.contents, 0..) |c, start| {
        if (visited[start] or std.mem.indexOfScalar(u8, goodWires, c) == null) continue;

        var prev = start;
        var cur = start;
        while (true) {
            visited[cur] = true;
            const next = self.nextAlongWire(cur, prev) orelse break; // Open end
            if (next == start) return true; // closed loop
            if (visited[next]) break; // Already been here before
            prev = cur;
            cur = next;
        }
    }
    return false;
}

/// Start with partial repair then guess and check options until solution is
/// found. Small optimization in using most constrained '.'.
///
/// recursive calls
fn fullRepair(self: *Day09) !bool {
    self.partialRepair() catch |err| switch (err) {
        error.InvalidLocation => return false, // dead end
    };

    const i = (try self.mostConstrained()) orelse return self.isSingleCircuit(); // board full
    if (try self.hasClosedLoop()) return false; // a loop closed but '.' remains

    const saved = try self.allocator.dupe(u8, self.contents);
    defer self.allocator.free(saved);

    var buf = goodWires.*;
    for (self.candidatesAt(i, &buf)) |piece| {
        self.contents[i] = piece;
        if (try self.fullRepair()) return true;
        @memcpy(self.contents, saved); // roll back guess
    }
    return false;
}

fn part2(self: *Day09) !usize {
    if (!try self.fullRepair()) return error.NoSolution;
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
