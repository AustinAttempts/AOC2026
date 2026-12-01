const std = @import("std");

const Day01 = @import("Day01.zig");

pub fn main(init: std.process.Init) !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var day01 = try Day01.init(init.io, allocator, "./inputs/2026_01.txt");
    defer day01.deinit();

    const answer = try day01.solve();
    std.debug.print("{f}\n", .{answer});
}

test {
    _ = Day01;
}
