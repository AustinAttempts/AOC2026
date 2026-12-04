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
    return .{ .part1 = try self.part1(), .part2 = try self.part2() };
}

/// Test every chunk until when repeated it matches.
fn longestPattern(self: *Day04, barcode: []const u8) !usize {
    for (1..barcode.len + 1) |len| {
        if (try self.isMatchingBarcode(barcode[0..len], barcode)) return len;
    }
    return barcode.len;
}

/// Check to see if a pattern can be repeated to match the original barcode.
/// Pattern length > 0
fn isMatchingBarcode(self: *Day04, pattern: []const u8, barcode: []const u8) !bool {
    const temp_pattern = try self.allocator.dupe(u8, pattern);
    defer self.allocator.free(temp_pattern);

    // replace ? with the first known color among its repeats (if any)
    for (temp_pattern, 0..) |*p, i| {
        if (p.* != '?') continue;
        var next_val = i + pattern.len;
        while (next_val < barcode.len) : (next_val += pattern.len) {
            if (barcode[next_val] != '?') {
                p.* = barcode[next_val];
                break;
            }
        }
        // if none found, p stays '?' (free position)
    }

    for (barcode, 0..) |c, i| {
        const p = temp_pattern[i % pattern.len];
        if (c != '?' and p != '?' and c != p) return false;
    }
    return true;
}

fn part1(self: *Day04) !usize {
    var barcodes_iter = std.mem.splitScalar(u8, self.contents, '\n');
    var pattern_lengths: usize = 0;

    while (barcodes_iter.next()) |barcode| {
        pattern_lengths += try self.longestPattern(barcode);
    }
    return pattern_lengths;
}

/// Remove all white space turning the list of barcodes into 1 large barcode
/// Returned barcode must be freed by user
fn buildBarcode(self: *Day04) ![]u8 {
    var barcode: std.ArrayList(u8) = .empty;
    defer barcode.deinit(self.allocator);

    for (self.contents) |c| {
        if (!std.ascii.isWhitespace(c)) {
            try barcode.append(self.allocator, c);
        }
    }

    return try barcode.toOwnedSlice(self.allocator);
}

fn part2(self: *Day04) !usize {
    const barcode = try self.buildBarcode();
    defer self.allocator.free(barcode);

    return try self.longestPattern(barcode);
}

test "Longest Pattern: No ?" {
    var day04 = try init(std.testing.io, std.testing.allocator, "tests/day04/2026_04_01.txt");
    defer day04.deinit();

    try std.testing.expectEqual(3, try day04.longestPattern("rgbrgbrgbr"));
    try std.testing.expectEqual(2, try day04.longestPattern("vrv"));
    try std.testing.expectEqual(5, try day04.longestPattern("ovyvoovy"));
    try std.testing.expectEqual(4, try day04.longestPattern("bvbgbvbg"));
    try std.testing.expectEqual(1, try day04.longestPattern("bbbbbbbb"));
}

test "Longest Pattern: With ?" {
    var day04 = try init(std.testing.io, std.testing.allocator, "tests/day04/2026_04_01.txt");
    defer day04.deinit();

    try std.testing.expectEqual(2, try day04.longestPattern("?rv"));
    try std.testing.expectEqual(5, try day04.longestPattern("o??v???y"));
    try std.testing.expectEqual(4, try day04.longestPattern("??bg?v??"));
    try std.testing.expectEqual(1, try day04.longestPattern("??b?????"));
    try std.testing.expectEqual(1, try day04.longestPattern("???"));
}

test "Day 04: part 1" {
    var day04_1 = try init(std.testing.io, std.testing.allocator, "tests/day04/2026_04_01.txt");
    defer day04_1.deinit();

    try std.testing.expectEqual(16, try day04_1.part1());
}

test "Day 04: part 2" {
    var day04_2 = try init(std.testing.io, std.testing.allocator, "tests/day04/2026_04_02.txt");
    defer day04_2.deinit();

    try std.testing.expectEqual(16, try day04_2.part2());
}
