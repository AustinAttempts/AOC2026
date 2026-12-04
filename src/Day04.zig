const std = @import("std");
const aoc = @import("aoc.zig");
const Day04 = @This();

const roygbv = "roygbv";

allocator: std.mem.Allocator,
contents: []u8,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day04 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );
    return Day04{ .allocator = allocator, .contents = file_contents };
}

pub fn deinit(self: *Day04) void {
    self.allocator.free(self.contents);
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day04) !Answer {
    _ = self;
    return .{ .part1 = null, .part2 = null };
}

/// Test every chunk until when repeated it matches.
/// on '?' check every color permutation before continuing
fn longestPattern(self: *Day04, barcode: []const u8) !usize {
    var pattern_len: usize = 0;
    var test_pattern = try self.allocator.alloc(u8, barcode.len);
    defer self.allocator.free(test_pattern);

    for (barcode, 0..) |c, i| {
        pattern_len = i + 1;
        if (c == '?') {
            for (roygbv) |color| {
                test_pattern[i] = color;
                if (try self.isMatchingBarcode(test_pattern[0..pattern_len], barcode)) {
                    return pattern_len;
                }
            }
        } else {
            test_pattern[i] = c;
            if (try self.isMatchingBarcode(test_pattern[0..pattern_len], barcode)) {
                return pattern_len;
            }
        }
    }
    return pattern_len;
}

/// Check to see if a pattern can be repeated to match the original barcode.
/// Pattern length > 0
fn isMatchingBarcode(self: *Day04, pattern: []const u8, barcode: []const u8) !bool {
    const pattern_repeats = (barcode.len / pattern.len) + 1; // longer pattern is ok because it will get trimmed
    var extended_pattern: []u8 = try self.allocator.alloc(u8, pattern_repeats);
    defer self.allocator.free(extended_pattern);

    // build the repeating pattern
    for (0..extended_pattern.len - 1) |i| {
        extended_pattern[i] = pattern[i % pattern.len];
    }

    // only care about the length of the actual barcode
    for (barcode, 0..) |c, i| {
        // ? can be anything so we ignore it
        if (c == '?') {
            continue;
        } else if (c != extended_pattern[i]) {
            return false;
        }
    }

    return true;
}

fn part1(self: *Day04) usize {
    _ = self;
    return 0;
}

test "Longest Pattern: No ?" {
    var day04 = try init(std.testing.io, std.testing.allocator, "tests/day04/2026_04.txt");
    defer day04.deinit();

    try std.testing.expectEqual(3, try day04.longestPattern("rgbrgbrgbr"));
    try std.testing.expectEqual(2, try day04.longestPattern("vrv"));
    try std.testing.expectEqual(5, try day04.longestPattern("ovyvoovy"));
    try std.testing.expectEqual(4, try day04.longestPattern("bvbgbvbg"));
    try std.testing.expectEqual(1, try day04.longestPattern("bbbbbbbb"));
}

test "Longest Pattern: With ?" {
    var day04 = try init(std.testing.io, std.testing.allocator, "tests/day04/2026_04.txt");
    defer day04.deinit();

    try std.testing.expectEqual(2, try day04.longestPattern("?rv"));
    try std.testing.expectEqual(5, try day04.longestPattern("o??v???y"));
    try std.testing.expectEqual(4, try day04.longestPattern("??bg?v??"));
    try std.testing.expectEqual(1, try day04.longestPattern("??b?????"));
    try std.testing.expectEqual(1, try day04.longestPattern("???"));
}

test "Day 04: part 1" {
    var day04_1 = try init(std.testing.io, std.testing.allocator, "tests/day04/2026_04.txt");
    defer day04_1.deinit();

    try std.testing.expectEqual(16, day04_1.part1());
}
