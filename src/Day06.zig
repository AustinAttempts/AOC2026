const std = @import("std");
const aoc = @import("aoc.zig");
const Day06 = @This();

pub const LED = struct {
    id: usize,
    connections: std.ArrayList(usize),

    pub fn init(id: usize) LED {
        return LED{ .id = id, .connections = .empty };
    }

    pub fn deinit(self: *LED, allocator: std.mem.Allocator) void {
        self.connections.deinit(allocator);
    }
};

pub const Graph = struct {
    leds: std.AutoArrayHashMapUnmanaged(usize, LED) = .empty,

    pub fn deinit(self: *Graph, allocator: std.mem.Allocator) void {
        for (self.leds.values()) |*led| {
            led.*.deinit(allocator);
        }
        self.leds.deinit(allocator);
    }

    fn findLed(self: *Graph, led_id: usize) ?*LED {
        for (self.leds.items) |*led| {
            if (led.*.id == led_id) return led;
        }
        return null;
    }

    fn getOrAddLED(self: *Graph, allocator: std.mem.Allocator, led_id: usize) !*LED {
        const gop = try self.leds.getOrPut(allocator, led_id);
        if (!gop.found_existing) {
            gop.value_ptr.* = LED.init(led_id);
        }

        return gop.value_ptr;
    }

    pub fn addEdge(self: *Graph, allocator: std.mem.Allocator, a: usize, b: usize) !void {
        try (try self.getOrAddLED(allocator, a)).connections.append(allocator, b);
        try (try self.getOrAddLED(allocator, b)).connections(allocator, a);
    }
};

allocator: std.mem.Allocator,
graph: Graph,

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day06 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(file_contents);

    return Day06{ .allocator = allocator, .graph = try buildGraph(allocator, file_contents) };
}

pub fn deinit(self: *Day06) void {
    self.graph.deinit(self.allocator);
}

fn buildGraph(allocator: std.mem.Allocator, input: []u8) !Graph {
    var graph: Graph = .{};

    // Break the inputs into lines
    var lines_iter = std.mem.tokenizeAny(u8, input, "\n");
    while (lines_iter.next()) |line| {
        // Pull out the first LED id
        var chunk_iter = std.mem.tokenizeAny(u8, line, "-,");
        const start_id = try std.fmt.parseUnsigned(usize, chunk_iter.next().?, 10);
        // parse through connected LED ids (',' seperated)
        while (chunk_iter.next()) |dest| {
            const dest_id = try std.fmt.parseUnsigned(usize, dest, 10);
            try graph.addEdge(allocator, start_id, dest_id);
        }
    }

    return graph;
}

/// return the middle LED.id from the graph
fn part1(self: *Day06) usize {
    _ = self;

    // TODO: parse graph for middle point
    return 0;
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day06) !Answer {
    _ = self;
    return .{ .part1 = null, .part2 = null };
}

test "Day 06: part 1" {
    var day06 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day06/2026_06.txt",
    );
    defer day06.deinit();

    try std.testing.expectEqual(6, day06.part1());
}
