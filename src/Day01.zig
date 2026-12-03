const std = @import("std");
const aoc = @import("aoc.zig");
const Day01 = @This();

contents: []u8,
allocator: std.mem.Allocator,
ids: std.StringArrayHashMapUnmanaged(usize),

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day01 {
    return Day01{ .allocator = allocator, .contents = try std.Io.Dir.cwd().readFileAlloc(io, path, allocator, .unlimited), .ids = .empty };
}

pub fn deinit(self: *Day01) void {
    self.allocator.free(self.contents);
    self.ids.deinit(self.allocator);
}

fn parseIds(self: *Day01) !void {
    var iter = std.mem.tokenizeScalar(u8, self.contents, '\n');
    while (iter.next()) |id| {
        const gop = try self.ids.getOrPut(self.allocator, id);
        gop.value_ptr.* = if (gop.found_existing) gop.value_ptr.* + 1 else 1;
    }
}

fn sortIds(self: *Day01) void {
    const sortContext = struct {
        values: []usize,
        pub fn lessThan(ctx: @This(), a_index: usize, b_index: usize) bool {
            return ctx.values[a_index] > ctx.values[b_index];
        }
    };

    self.ids.sort(sortContext{ .values = self.ids.values() });
}

fn part1(self: *Day01) !usize {
    var result: usize = 1;
    for (self.ids.keys()[0..3]) |key| {
        result *= try std.fmt.parseInt(usize, key, 10);
    }
    return result;
}

fn part2(self: *Day01) !usize {
    var result: usize = 1;
    for (self.ids.keys()[self.ids.keys().len - 3 ..]) |key| {
        result *= try std.fmt.parseInt(usize, key, 10);
    }
    return result;
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day01) !Answer {
    try self.parseIds();
    self.sortIds();
    return .{ .part1 = try self.part1(), .part2 = try self.part2() };
}

test "Day 01: part 1" {
    var day01 = try init(std.testing.io, std.testing.allocator, "tests/day01/2026_01.txt");
    defer day01.deinit();

    try day01.parseIds();
    day01.sortIds();

    try std.testing.expectEqual(186276, try day01.part1());
}

test "Day 01: part 2" {
    var day01 = try init(std.testing.io, std.testing.allocator, "tests/day01/2026_01.txt");
    defer day01.deinit();

    try day01.parseIds();
    day01.sortIds();

    try std.testing.expectEqual(193050, try day01.part2());
}
