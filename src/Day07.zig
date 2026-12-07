const std = @import("std");
const aoc = @import("aoc.zig");
const Day07 = @This();

const Point = struct { x: i64, y: i64 };

const Rule = enum {
    at,
    from,
    between,
    unknown,
};

allocator: std.mem.Allocator,
instructions: std.ArrayList([]const u8),
placed: std.StringArrayHashMapUnmanaged(Point) = .empty,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day07 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(file_contents);

    var instructions: std.ArrayList([]const u8) = .empty;

    var contents_iter = std.mem.splitScalar(u8, file_contents, '\n');
    while (contents_iter.next()) |line| {
        if (line.len == 0) continue;
        try instructions.append(allocator, try allocator.dupe(u8, line));
    }

    return Day07{
        .allocator = allocator,
        .instructions = instructions,
    };
}

pub fn deinit(self: *Day07) void {
    for (self.instructions.items) |item| {
        self.allocator.free(item);
    }
    self.instructions.deinit(self.allocator);

    self.placed.deinit(self.allocator);
}

pub const Answer = aoc.Answer([]u8, []u8);

pub fn solve(self: *Day07) !Answer {
    const p = try self.part1("SHOVEL");
    const str_p = try self.allocator.print("{d},{d}", .{ p.x, p.y });

    // identical logic to Part 1 should work
    const p2 = try self.part1("X");
    const str_p2 = try self.allocator.print("{d},{d}", .{ p2.x, p2.y });

    return .{ .part1 = str_p, .part2 = str_p2 };
}

/// If the instruction results in a new Point add the point to our found map
/// and return true. Else, initalize the point and make it null then return false
fn parsedInstruction(self: *Day07, instruction: []const u8) !bool {
    var rule_type: Rule = Rule.unknown;
    const at_idx = std.mem.find(u8, instruction, "at");
    const from_idx = std.mem.find(u8, instruction, "from");
    const between_idx = std.mem.find(u8, instruction, "between");

    if (at_idx != null) {
        rule_type = Rule.at;
    } else if (from_idx != null) {
        rule_type = Rule.from;
    } else if (between_idx != null) {
        rule_type = Rule.between;
    }

    switch (rule_type) {
        Rule.at => {
            var contents_iter = std.mem.splitScalar(u8, instruction, ' ');
            const key = contents_iter.next().?; // First chunk is name
            _ = contents_iter.next(); // "is"
            _ = contents_iter.next(); // "at"
            const point_str = contents_iter.next().?; // "x,y"

            var point_iter = std.mem.splitScalar(u8, point_str, ',');
            const x: i64 = try std.fmt.parseInt(i64, point_iter.next().?, 10);
            const y: i64 = try std.fmt.parseInt(i64, point_iter.next().?, 10);

            const gop = try self.placed.getOrPut(self.allocator, key);
            gop.value_ptr.* = Point{ .x = x, .y = y };
            return true;
        },
        Rule.from => {
            var contents_iter = std.mem.splitScalar(u8, instruction, ' ');
            const key = contents_iter.next().?; // First chunk is key
            _ = contents_iter.next(); // "is"
            const point_str = contents_iter.next().?; // "x,y"
            var point_iter = std.mem.splitScalar(u8, point_str, ',');
            const x_dist: i64 = try std.fmt.parseInt(i64, point_iter.next().?, 10);
            const y_dist: i64 = try std.fmt.parseInt(i64, point_iter.next().?, 10);
            _ = contents_iter.next(); // "from"
            const source = contents_iter.next().?; // source of point

            if (self.placed.get(source)) |p| {
                const new_point = Point{
                    .x = p.x + x_dist,
                    .y = p.y + y_dist,
                };

                const new_gop = try self.placed.getOrPut(self.allocator, key);
                new_gop.value_ptr.* = new_point;
                return true;
            }

            // If we have at least one of these points we can find the other
            if (self.placed.get(key)) |p| {
                const new_point = Point{
                    .x = p.x - x_dist,
                    .y = p.y - y_dist,
                };

                const new_gop = try self.placed.getOrPut(self.allocator, source);
                new_gop.value_ptr.* = new_point;
                return true;
            }
            return false;
        },
        Rule.between => {
            var contents_iter = std.mem.splitScalar(u8, instruction, ' ');
            const key = contents_iter.next().?; // First chunk is key
            _ = contents_iter.next(); // "is"
            _ = contents_iter.next(); // "between"
            const a = contents_iter.next().?; // A
            _ = contents_iter.next(); // "and"
            const b = contents_iter.next().?; // b

            if (self.placed.get(a)) |p_a| {
                if (self.placed.get(b)) |p_b| {
                    const new_point = Point{
                        .x = @divTrunc(p_a.x + p_b.x, 2),
                        .y = @divTrunc(p_a.y + p_b.y, 2),
                    };

                    const new_gop = try self.placed.getOrPut(self.allocator, key);
                    new_gop.value_ptr.* = new_point;
                    return true;
                }
            }

            // If we have any 2 of these points we can find the 3rd
            if (self.placed.get(key)) |p_key| {
                if (self.placed.get(a)) |p_a| {
                    // Point b is 2d from p_a where d is distance between
                    // p_key and p_a. (direction of d matters)
                    const new_point = Point{
                        .x = 2 * p_key.x - p_a.x,
                        .y = 2 * p_key.y - p_a.y,
                    };

                    const new_gop = try self.placed.getOrPut(self.allocator, b);
                    new_gop.value_ptr.* = new_point;
                    return true;
                } else if (self.placed.get(b)) |p_b| {
                    // Point a is 2d from p_b where d is distance between
                    // p_key and p_b. (direction of d matters)
                    const new_point = Point{
                        .x = 2 * p_key.x - p_b.x,
                        .y = 2 * p_key.y - p_b.y,
                    };

                    const new_gop = try self.placed.getOrPut(self.allocator, a);
                    new_gop.value_ptr.* = new_point;
                    return true;
                }
            }

            return false;
        },
        Rule.unknown => {
            std.debug.print("unknown instruction type. Can not parse\n", .{});
            return error.unknown;
        },
    }
}

/// Find the coordinates of the target
///
/// Brute force every instruction then place.
///
/// Note: better solution is probably to build a tree from target node then
/// backwards calculate points through the tree
fn part1(self: *Day07, target: []const u8) !Point {
    while (true) {
        if (self.placed.get(target)) |p| return p;
        const before = self.placed.count();
        for (self.instructions.items) |instr| {
            _ = try self.parsedInstruction(instr);
        }
        if (self.placed.count() == before) return error.NoSolution;
    }
}

test "Day 07: Part 1" {
    var day07 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day07/2026_07_01.txt",
    );
    defer day07.deinit();

    const p = try day07.part1("SHOVEL");
    try std.testing.expectEqual(@as(i64, 10185), p.x);
    try std.testing.expectEqual(@as(i64, 13797), p.y);
}

test "Day 07: Part 2" {
    var day07 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day07/2026_07_02.txt",
    );
    defer day07.deinit();

    const p_a = try day07.part1("A");
    try std.testing.expectEqual(@as(i64, 0), p_a.x);
    try std.testing.expectEqual(@as(i64, 0), p_a.y);

    const p_b = try day07.part1("B");
    try std.testing.expectEqual(@as(i64, -6), p_b.x);
    try std.testing.expectEqual(@as(i64, 0), p_b.y);

    const p_c = try day07.part1("C");
    try std.testing.expectEqual(@as(i64, 6), p_c.x);
    try std.testing.expectEqual(@as(i64, 0), p_c.y);

    const p_d = try day07.part1("D");
    try std.testing.expectEqual(@as(i64, 2), p_d.x);
    try std.testing.expectEqual(@as(i64, 0), p_d.y);

    const p_e = try day07.part1("E");
    try std.testing.expectEqual(@as(i64, 10), p_e.x);
    try std.testing.expectEqual(@as(i64, 0), p_e.y);
}
