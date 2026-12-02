const std = @import("std");

const Day01 = @import("Day01.zig");
const Day02 = @import("Day02.zig");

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
}

test {
    _ = Day01;
    _ = Day02;
}
