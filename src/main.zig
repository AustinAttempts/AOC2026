const std = @import("std");

const Day01 = @import("Day01.zig");
const Day02 = @import("Day02.zig");
const Day03 = @import("Day03.zig");
const Day04 = @import("Day04.zig");
const Day05 = @import("Day05.zig");
const Day06 = @import("Day06.zig");
const Day07 = @import("Day07.zig");
const Day08 = @import("Day08.zig");
const Day09 = @import("Day09.zig");
const Day10 = @import("Day10.zig");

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

    var day04 = try Day04.init(init.io, allocator, "./inputs/2026_04.txt");
    defer day04.deinit();

    std.debug.print("{f}\n", .{try day04.solve()});

    std.debug.print("---------- Day 05 ----------\n", .{});

    var day05 = try Day05.init(init.io, allocator, "./inputs/2026_05.txt");
    defer day05.deinit();

    std.debug.print("{f}\n", .{try day05.solve()});

    std.debug.print("---------- Day 06 ----------\n", .{});

    var day06 = try Day06.init(init.io, allocator, "./inputs/2026_06.txt");
    defer day06.deinit();

    const day06_answer = try day06.solve();
    defer allocator.free(day06_answer.part2.?);
    std.debug.print("{f}\n", .{day06_answer});

    std.debug.print("---------- Day 07 ----------\n", .{});

    var day07 = try Day07.init(init.io, allocator, "./inputs/2026_07.txt");
    defer day07.deinit();

    const day07_answer = try day07.solve();
    defer allocator.free(day07_answer.part1.?);
    defer allocator.free(day07_answer.part2.?);
    std.debug.print("{f}\n", .{day07_answer});

    std.debug.print("---------- Day 08 ----------\n", .{});

    var day08 = try Day08.init(init.io, allocator, "./inputs/2026_08.txt");
    defer day08.deinit();

    const day08_answer = try day08.solve();
    defer allocator.free(day08_answer.part1.?);
    defer allocator.free(day08_answer.part2.?);

    std.debug.print("{f}\n", .{day08_answer});

    std.debug.print("---------- Day 09 ----------\n", .{});

    var day09 = try Day09.init(init.io, allocator, "./inputs/2026_09.txt");
    defer day09.deinit();

    std.debug.print("{f}\n", .{try day09.solve()});

    std.debug.print("---------- Day 10 ----------\n", .{});

    var day10 = try Day10.init(init.io, allocator, "./inputs/2026_10.txt");
    defer day10.deinit();

    std.debug.print("{f}\n", .{try day10.solve()});
}

test {
    _ = Day01;
    _ = Day02;
    _ = Day03;
    _ = Day04;
    _ = Day05;
    _ = Day06;
    _ = Day07;
    _ = Day08;
    _ = Day09;
    _ = Day10;
}
