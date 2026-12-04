const std = @import("std");

const Day01 = @import("Day01.zig");
const Day02 = @import("Day02.zig");
const Day03 = @import("Day03.zig");
const Day04 = @import("Day04.zig");

pub fn main(init: std.process.Init) !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    std.debug.print("---------- Day 01 ----------\n", .{});

    var day01 = try Day01.init(init.io, allocator, "./inputs/2026_01.txt");
    defer day01.deinit();

    std.debug.print("{f}\n", .{try day01.solve()});

    std.debug.print("---------- Day 02 ----------\n", .{});

    var day02 = try Day02.init(init.io, allocator, "./inputs/2026_02.txt");
    defer day02.deinit();

    std.debug.print("{f}\n", .{try day02.solve()});

    std.debug.print("---------- Day 03 ----------\n", .{});

    var day03 = try Day03.init(init.io, allocator, "./inputs/2026_03.txt");
    defer day03.deinit();

    std.debug.print("{f}\n", .{try day03.solve()});

    std.debug.print("---------- Day 04 ----------\n", .{});

    var day04 = try Day03.init(init.io, allocator, "./inputs/2026_04.txt");
    defer day04.deinit();

    std.debug.print("{f}\n", .{try day04.solve()});
}

test {
    _ = Day01;
    _ = Day02;
    _ = Day03;
    _ = Day04;
}
