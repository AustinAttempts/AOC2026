const std = @import("std");
const aoc = @import("aoc.zig");
const Day05 = @This();

allocator: std.mem.Allocator,
button_list: [][]u8,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day05 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(file_contents);

    const button_list = try parseButtons(allocator, file_contents);

    return Day05{ .allocator = allocator, .button_list = button_list };
}

pub fn deinit(self: *Day05) void {
    for (self.button_list) |btn| {
        self.allocator.free(btn);
    }
    self.allocator.free(self.button_list);
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day05) !Answer {
    return .{ .part1 = try self.part1(), .part2 = try self.part2() };
}

/// Owner is responsible for freeing returned button list
fn parseButtons(allocator: std.mem.Allocator, file_contents: []const u8) ![][]u8 {
    var btns_list: std.ArrayList([]u8) = .empty;
    defer btns_list.deinit(allocator);

    // trim '\n', '\r' from list
    const trimmed_contents = std.mem.trim(u8, file_contents, "\n\r");

    // split buttons by ' ' (spaces)
    var contents_iter = std.mem.splitScalar(u8, trimmed_contents, ' ');
    while (contents_iter.next()) |btn| {
        // trim '[' & ']' form button
        const trimmed = std.mem.trim(u8, btn, "[]");

        try btns_list.append(allocator, try allocator.dupe(u8, trimmed));
    }

    // Add an option that is equal to not pressing a button
    try btns_list.append(allocator, try allocator.dupe(u8, "SKIP"));

    return try btns_list.toOwnedSlice(allocator);
}

/// All possible buttons are:
///
/// [A] - Appends A to start_val
///
/// [*A] - Multiplies start_val by A
///
/// [/A] - Divide start_val by A
///
/// [A->B] - Replace all A with B (A & B can only be 1 digit)
///
/// [oct] - replace start_val with its octal value
///
/// [bksp] - remove right most value
///
/// [SKIP] - keep start_val
///
/// User is responsible for return data freeing
fn fancyCalculate(self: *Day05, start_val: []const u8, btn: []const u8) ![]u8 {
    // String buttons
    if (std.mem.eql(u8, btn, "SKIP")) {
        return try self.allocator.dupe(u8, start_val);
    } else if (std.mem.eql(u8, btn, "bksp")) {
        if (start_val.len <= 1) {
            return try self.allocator.dupe(u8, "0");
        }
        return try self.allocator.dupe(u8, start_val[0 .. start_val.len - 1]);
    } else if (std.mem.eql(u8, btn, "oct")) {
        const val: usize = try std.fmt.parseUnsigned(usize, start_val, 10); // base 10 parse
        return try self.allocator.print("{o}", .{val}); // conver to octal
    }

    // Math Operations
    if (btn[0] == '*' or btn[0] == '/') {
        const btn_val: usize = try std.fmt.parseUnsigned(usize, btn[1..], 10);
        const val: usize = try std.fmt.parseUnsigned(usize, start_val, 10);
        if (btn[0] == '*') {
            return try self.allocator.print("{d}", .{val * btn_val});
        } else {
            return try self.allocator.print("{d}", .{val / btn_val});
        }
    }

    // Replace Operation (only works if A is 1 character)
    if (btn.len == 4 and btn[1] == '-' and btn[2] == '>') {
        const return_val = try self.allocator.dupe(u8, start_val);
        for (start_val, 0..) |c, i| {
            if (c == btn[0]) {
                return_val[i] = btn[3];
            }
        }
        return return_val;
    }

    // Append Operation
    if (start_val.len == 1 and start_val[0] == '0') {
        return try self.allocator.dupe(u8, btn);
    }
    const return_val = try self.allocator.alloc(u8, start_val.len + btn.len);
    @memcpy(return_val[0..start_val.len], start_val);
    @memcpy(return_val[start_val.len..], btn);
    return return_val;
}

fn part1(self: *Day05) !usize {
    // Every display string reached so far. The map owns the key strings.
    var seen = std.StringHashMap(void).init(self.allocator);
    defer {
        var it = seen.keyIterator();
        while (it.next()) |k| self.allocator.free(k.*);
        seen.deinit();
    }

    var values = std.AutoHashMap(usize, void).init(self.allocator);
    defer values.deinit();

    // BFS queue of strings borrowed from `seen`; `head` is the front.
    var queue: std.ArrayList([]u8) = .empty;
    defer queue.deinit(self.allocator);

    const start = try self.allocator.dupe(u8, "0");
    try seen.put(start, {});
    try values.put(0, {});
    try queue.append(self.allocator, start);

    const max_presses: usize = 3;
    var head: usize = 0;
    for (0..max_presses) |_| {
        // Everything up to here was reached with this many presses;
        // values appended below belong to the next level.
        const level_end = queue.items.len;

        while (head < level_end) : (head += 1) {
            const val = queue.items[head];

            for (self.button_list) |btn| {
                const next = try self.fancyCalculate(val, btn);

                // Already reached in the same or fewer presses: drop it.
                if (seen.contains(next)) {
                    self.allocator.free(next);
                    continue;
                }

                try seen.put(next, {});
                try queue.append(self.allocator, next);
                try values.put(try std.fmt.parseUnsigned(usize, next, 10), {});
            }
        }
    }

    var sum_of_presses: usize = 0;
    var values_iter = values.keyIterator();
    while (values_iter.next()) |value| {
        sum_of_presses += value.*;
    }

    return sum_of_presses;
}

/// BFS over every display value reachable with unlimited presses,
/// discarding any value longer than 4 digits.
fn part2(self: *Day05) !usize {
    // Every display string reached so far. The map owns the key strings.
    var seen = std.StringHashMap(void).init(self.allocator);
    defer {
        var it = seen.keyIterator();
        while (it.next()) |k| self.allocator.free(k.*);
        seen.deinit();
    }

    var values = std.AutoHashMap(usize, void).init(self.allocator);
    defer values.deinit();

    // BFS queue of strings borrowed from `seen`; `head` is the front.
    var queue: std.ArrayList([]u8) = .empty;
    defer queue.deinit(self.allocator);

    const start = try self.allocator.dupe(u8, "0");
    try seen.put(start, {});
    try values.put(0, {});
    try queue.append(self.allocator, start);

    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const val = queue.items[head];

        for (self.button_list) |btn| {
            const next = try self.fancyCalculate(val, btn);

            // Over the 4 digit cap, or already found: drop it.
            if (next.len > 4 or seen.contains(next)) {
                self.allocator.free(next);
                continue;
            }

            try seen.put(next, {});
            try queue.append(self.allocator, next);
            try values.put(try std.fmt.parseUnsigned(usize, next, 10), {});
        }
    }

    var sum: usize = 0;
    var key_iter = values.keyIterator();
    while (key_iter.next()) |key| {
        sum += key.*;
    }
    return sum;
}

test "Day 05: part 1" {
    var day05 = try init(std.testing.io, std.testing.allocator, "tests/day05/2026_05.txt");
    defer day05.deinit();

    try std.testing.expectEqual(4268, try day05.part1());
}

test "Day 05: part 2" {
    var day05 = try init(std.testing.io, std.testing.allocator, "tests/day05/2026_05.txt");
    defer day05.deinit();

    try std.testing.expectEqual(35332647, try day05.part2());
}
