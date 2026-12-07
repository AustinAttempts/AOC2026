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

const Point = struct { x: i64, y: i64 };
const Known = struct { id: usize, at: Point };
const Ref = struct { at: Point, dist: std.AutoHashMapUnmanaged(usize, usize) };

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

    const graph = try buildGraph(allocator, file_contents);

    return Day06{
        .allocator = allocator,
        .graph = graph,
    };
}

pub fn deinit(self: *Day06) void {
    self.graph.deinit(self.allocator);
}

pub const Answer = aoc.Answer(usize, []u8);

/// user must free part 2
pub fn solve(self: *Day06) !Answer {
    const p = try self.part2(.{
        .{ .id = 1, .at = .{ .x = 47, .y = 30 } },
        .{ .id = 2, .at = .{ .x = 29, .y = 59 } },
        .{ .id = 3, .at = .{ .x = 56, .y = 35 } },
    }, 2026);
    const str_p = try self.allocator.print("{d},{d}", .{ p.x, p.y });

    return .{ .part1 = try self.part1(), .part2 = str_p };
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

/// BFS steps from start to every LED. Caller must deinit the result.
fn distances(self: *Day06, start: usize) !std.AutoHashMapUnmanaged(usize, usize) {
    var dist: std.AutoHashMapUnmanaged(usize, usize) = .empty;

    var queue: std.ArrayList(usize) = .empty;
    defer queue.deinit(self.allocator);

    try dist.put(self.allocator, start, 0);
    try queue.append(self.allocator, start);

    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const id = queue.items[head];
        const d = dist.get(id).?;
        for (self.graph.leds.get(id).?.connections.items) |next| {
            const gop = try dist.getOrPut(self.allocator, next);
            if (gop.found_existing) continue; // already visited
            gop.value_ptr.* = d + 1;
            try queue.append(self.allocator, next);
        }
    }

    return dist;
}

/// return the middle LED.id from the graph
fn part1(self: *Day06) !usize {
    var shortest_id: usize = 0;
    var min_dist: usize = std.math.maxInt(usize);

    for (self.graph.leds.keys()) |id| {
        var dist = try self.distances(id);
        defer dist.deinit(self.allocator);

        var d: usize = 0;
        var it = dist.valueIterator();
        while (it.next()) |v| {
            d = @max(d, v.*);
        }

        if (d < min_dist) {
            shortest_id = id;
            min_dist = d;
        }
    }

    return shortest_id;
}

fn manhattanDist(a: Point, b: Point) usize {
    return @abs(a.x - b.x) + @abs(a.y - b.y);
}

fn locate(refs: []const Ref, target: usize) ?Point {
    const r: i64 = @intCast(refs[0].dist.get(target).?);
    var found: ?Point = null;
    var dx: i64 = -r;
    while (dx <= r) : (dx += 1) {
        const dy = r - @as(i64, @intCast(@abs(dx)));
        for ([_]i64{ dy, -dy }) |sy| {
            const p: Point = .{ .x = refs[0].at.x + dx, .y = refs[0].at.y + sy };
            const ok = for (refs[1..]) |ref| {
                if (manhattanDist(p, ref.at) != ref.dist.get(target).?) break false;
            } else true;
            if (!ok) continue;
            if (found) |f| if (f.x != p.x or f.y != p.y) return null;
            found = p;
        }
    }
    return found;
}

/// return the coordinates to the requested LED
///
/// Calculate the min distance from 3 known points to a target ID.  Draw a
/// diamonds around each known point at the min distance. Where those 3 diamonds
/// intersect is the location of the target.
/// If target is not immeditaly reachable add more points
///
/// Refer to: Trilateration using Manhattan Distance
fn part2(self: *Day06, known: [3]Known, target: usize) !Point {
    var refs: std.ArrayList(Ref) = .empty;
    defer {
        for (refs.items) |*ref| ref.dist.deinit(self.allocator);
        refs.deinit(self.allocator);
    }
    var placed: std.AutoHashMapUnmanaged(usize, void) = .empty;
    defer placed.deinit(self.allocator);

    for (known) |k| {
        try refs.append(self.allocator, .{ .at = k.at, .dist = try self.distances(k.id) });
        try placed.put(self.allocator, k.id, {});
    }

    var target_p = locate(refs.items, target);
    while (target_p == null) {
        const ref_len = refs.items.len;
        for (self.graph.leds.keys()) |id| {
            if (placed.contains(id)) continue;
            if (locate(refs.items, id)) |new_p| {
                try placed.put(self.allocator, id, {});
                try refs.append(self.allocator, .{ .at = new_p, .dist = try self.distances(id) });
                if (locate(refs.items, target) != null) break; // enough references now
            }
        }

        // No new points so we are stuck
        if (ref_len == refs.items.len) return error.Stalled;

        target_p = locate(refs.items, target);
    }

    return target_p.?;
}

test "Day 06: part 1" {
    var day06 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day06/2026_06.txt",
    );
    defer day06.deinit();

    try std.testing.expectEqual(6, try day06.part1());
}

test "Day 06: part 2" {
    var day06 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day06/2026_06.txt",
    );
    defer day06.deinit();

    const p = try day06.part2(.{
        .{ .id = 1, .at = .{ .x = 11, .y = 20 } },
        .{ .id = 2, .at = .{ .x = 10, .y = 22 } },
        .{ .id = 3, .at = .{ .x = 12, .y = 20 } },
    }, 7);

    const str_p = try day06.allocator.print("{d},{d}", .{ p.x, p.y });
    defer day06.allocator.free(str_p);

    try std.testing.expectEqualStrings("12,22", str_p);
}
