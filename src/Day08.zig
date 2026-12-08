const std = @import("std");
const aoc = @import("aoc.zig");
const Day08 = @This();

allocator: std.mem.Allocator,
seed: []u8,
pswd_start: usize,
pswd_len: usize,
seed_str: std.ArrayList(u8) = .empty,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day08 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(file_contents);

    var lines = std.mem.tokenizeAny(u8, file_contents, "\n");
    var chunks: [3][]const u8 = undefined;
    for (&chunks) |*chunk| {
        const line = lines.next() orelse return error.InvaidInput;
        var parts = std.mem.splitSequence(u8, line, ": ");
        _ = parts.next();
        chunk.* = parts.next() orelse return error.InvalidInput;
    }

    return Day08{
        .allocator = allocator,
        .seed = try allocator.dupe(u8, chunks[0]),
        .pswd_start = try std.fmt.parseUnsigned(usize, chunks[1], 10),
        .pswd_len = try std.fmt.parseUnsigned(usize, chunks[2], 10),
    };
}

pub fn deinit(self: *Day08) void {
    self.allocator.free(self.seed);
    self.seed_str.deinit(self.allocator);
}

pub const Answer = aoc.Answer([]const u8, []const u8);

pub fn solve(self: *Day08) !Answer {
    return .{ .part1 = try self.part1(), .part2 = try self.part2() };
}

/// build the string from the key to as long as it needs to be to get the password
fn buildFromKey(self: *Day08) !void {
    var step: usize = 0;
    const required_len: usize = (self.pswd_start - 1) + self.pswd_len;

    try self.seed_str.appendSlice(self.allocator, self.seed);

    while (self.seed_str.items.len < required_len) : (step += 1) {
        const slice = self.seed_str.items[step .. (2 * step) + 1];
        const reversed_slice = try self.allocator.dupe(u8, slice);
        defer self.allocator.free(reversed_slice);
        std.mem.reverse(u8, reversed_slice);
        try self.seed_str.appendSlice(self.allocator, reversed_slice);
    }
}

/// user is responsible for freeing returned string
fn part1(self: *Day08) ![]const u8 {
    try self.buildFromKey();

    const start = self.pswd_start - 1;
    const end = start + self.pswd_len;
    return try self.allocator.dupe(u8, self.seed_str.items[start..end]);
}

/// backwards calculate item from index. Only requires inital seed
///
/// refer to ./docs/day08.txt for logic
fn calcValue(self: *Day08, i: usize) u8 {
    const L = self.seed.len;
    var index = i;
    while (index >= L) {
        const root: usize = std.math.sqrt(1 + 8 * (index - L));
        const block = (root - 1) / 2;
        const start = L + block * (block + 1) / 2;
        const offset = index - start;
        index = 2 * block - offset;
    }

    return self.seed[index];
}

/// My assumption is building a string this large with this many allocations
/// will take to long and we need to figure out a better system.
///
/// user is responsible for freeing returned string
fn part2(self: *Day08) ![]const u8 {
    const new_start = self.pswd_start + 100000000000000 - 1;

    const password: []u8 = try self.allocator.alloc(u8, self.pswd_len);
    for (0..password.len) |i| {
        password[i] = self.calcValue(new_start + i);
    }
    return password;
}

test "Day 08: Part 1" {
    var day08 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day08/2026_08.txt",
    );
    defer day08.deinit();
    try day08.buildFromKey();

    const pswd = try day08.part1();
    defer std.testing.allocator.free(pswd);

    try std.testing.expectEqualStrings("dceacbed", pswd);
}

test "Day 08: Part 2" {
    var day08 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day08/2026_08.txt",
    );
    defer day08.deinit();

    const pswd = try day08.part2();
    defer std.testing.allocator.free(pswd);

    try std.testing.expectEqualStrings("edebcaac", pswd);
}
