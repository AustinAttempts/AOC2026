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
        try (try self.getOrAddLED(allocator, b)).connections.append(allocator, a);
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

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day06) !Answer {
    return .{ .part1 = try self.part1(), .part2 = try self.part2(2026) };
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

fn farthest(self: *Day06, start: usize) !usize {
    var dist: std.AutoHashMapUnmanaged(usize, usize) = .empty;
    defer dist.deinit(self.allocator);

    var queue: std.ArrayList(usize) = .empty;
    defer queue.deinit(self.allocator);

    try dist.put(self.allocator, start, 0);
    try queue.append(self.allocator, start);

    var max: usize = 0;
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const id = queue.items[head];
        const d = dist.get(id).?;
        max = @max(max, d);
        for (self.graph.leds.get(id).?.connections.items) |next| {
            const gop = try dist.getOrPut(self.allocator, next);
            if (gop.found_existing) continue; // already visited
            gop.value_ptr.* = d + 1;
            try queue.append(self.allocator, next);
        }
    }

    return max;
}

/// return the middle LED.id from the graph
fn part1(self: *Day06) !usize {
    var shortest_id: usize = 0;
    var min_dist: usize = std.math.maxInt(usize);

    for (self.graph.leds.keys()) |id| {
        const d = try self.farthest(id);
        if (d < min_dist) {
            shortest_id = id;
            min_dist = d;
        }
    }

    return shortest_id;
}

/// return the coordinates to the requested id as a string
fn part2(self: *Day06, led_id: usize) ![]u8 {
    _ = self;
    _ = led_id;

    // led.id 1 = (47,30)
    // led.id 2 = (29,59)
    // led.id 3 = (56,35)

    return 0;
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

test "Day 06: part 2" {
    var day06 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day06/2026_06.txt",
    );
    defer day06.deinit();

    // led.id 1 = (11,20)
    // led.id 2 = (10,22)
    // led.id 3 = (12,20)

    try std.testing.expectEqualStrings("12,23", try day06.part2(7));
}
