const std = @import("std");
const aoc = @import("aoc.zig");
const Day10 = @This();

pub const Region = struct {
    pub const Maze = struct {
        allocator: std.mem.Allocator,
        grid: []u8,
        width: usize,
        start: usize,
        target: usize,

        pub fn init(allocator: std.mem.Allocator, grid: []u8, width: usize) !Maze {
            const start: usize = std.mem.findScalar(u8, grid, '@') orelse return error.InvalidInput;
            const target: usize = std.mem.findScalar(u8, grid, 'S') orelse return error.InvalidInput;

            return Maze{
                .allocator = allocator,
                .grid = grid,
                .width = width,
                .start = start,
                .target = target,
            };
        }

        pub fn deinit(self: *Maze) void {
            self.allocator.free(self.grid);
        }

        /// Use A* to find the shortest path from start to target.
        /// return the minimum number of steps found to go from start to target.
        pub fn solveMaze(self: *Maze) !usize {
            var open: std.PriorityQueue(Node, void, lessThan) = .empty;
            defer open.deinit(self.allocator);

            var best_g: []usize = try self.allocator.alloc(usize, self.grid.len);
            defer self.allocator.free(best_g);

            @memset(best_g, std.math.maxInt(usize));
            best_g[self.start] = 0;

            try open.push(self.allocator, Node{ .idx = self.start, .g = 0, .f = self.heurisitic(self.start) });
            while (open.pop()) |node| {
                if (node.g > best_g[node.idx]) continue; // stale entry
                if (node.idx == self.target) return node.g;

                const neighbors = [_]usize{
                    node.idx - 1,
                    node.idx + 1,
                    node.idx - self.width,
                    node.idx + self.width,
                };

                for (neighbors) |n| {
                    if (n < 0 or n >= self.grid.len or self.grid[n] == '#') continue;
                    const g = node.g + 1;
                    if (g < best_g[n]) {
                        best_g[n] = g;
                        try open.push(self.allocator, Node{ .idx = n, .g = g, .f = g + self.heurisitic(n) });
                    }
                }
            }

            return error.NoAnswer;
        }

        /// idx = cell
        /// g = number of steps from start to this cell
        /// h = number of steps from this cell to target
        const Node = struct { idx: usize, g: usize, f: usize };

        fn lessThan(_: void, a: Node, b: Node) std.math.Order {
            return std.math.order(a.f, b.f);
        }

        fn heurisitic(self: *const Maze, i: usize) usize {
            const x = i % self.width;
            const y = i / self.width;
            const tx = self.target % self.width;
            const ty = self.target / self.width;

            // prevent usize overflow
            const x_dist = @max(x, tx) - @min(x, tx);
            const y_dist = @max(y, ty) - @min(y, ty);

            // Manhattan Dist
            return x_dist + y_dist;
        }
    };

    allocator: std.mem.Allocator,
    mazes: std.ArrayList(Maze),

    pub fn init(allocator: std.mem.Allocator, map: []const u8) !Region {
        const width = std.mem.findScalar(u8, map, '\n') orelse return error.InvalidInput;
        const stride = width + 1; // rows end in '\n'
        const height = (map.len + 1) / stride;

        var mazes: std.ArrayList(Maze) = .empty;

        var start_col: usize = 0;
        var end_col: usize = 0;
        for (0..width) |col| {
            end_col = col;
            var wall: bool = true;
            for (0..height) |row| {
                if (map[row * stride + col] != '#') {
                    wall = false;
                    break;
                }
            }
            if (wall and col > start_col) {
                // [start_col, col] inclusive is one maze
                const maze_width: usize = col - start_col + 1;
                const grid = try allocator.alloc(u8, maze_width * height);
                for (0..height) |row| {
                    const src = map[row * stride + start_col ..][0..maze_width];
                    @memcpy(grid[row * maze_width ..][0..maze_width], src);
                }
                try mazes.append(allocator, try Maze.init(allocator, grid, maze_width));
                start_col = end_col;
            }
        }

        return Region{ .allocator = allocator, .mazes = mazes };
    }

    pub fn deinit(self: *Region) void {
        for (self.mazes.items) |*m| {
            m.deinit();
        }
        self.mazes.deinit(self.allocator);
    }

    /// Get each Robot to the shelter in the minimum steps possible.
    /// return the total number of steps taken by each robot in the map.
    pub fn solveMap(self: *Region) !usize {
        var min_instructions: usize = 0;
        for (self.mazes.items) |*m| {
            min_instructions += try m.solveMaze();
        }
        return min_instructions;
    }

    const max_robots = 12; // need to verify
    const State = [max_robots]u16;
    const RegionNode = struct { state: State, g: usize, f: usize };

    fn regionLessThan(_: void, a: RegionNode, b: RegionNode) std.math.Order {
        return std.math.order(a.f, b.f);
    }

    fn regionHeurisitic(self: *Region, state: State) usize {
        var max: usize = 0;
        for (self.mazes.items, 0..) |*m, i| {
            max = @max(max, m.heurisitic(state[i]));
        }
        return max;
    }

    // TODO: part 2 implementation
    pub fn solveRegion(self: *Region) !usize {
        if (self.mazes.items.len > max_robots) return error.TooManyRobots;
        var start: State = @splat(0);
        for (self.mazes.items, 0..) |m, i| {
            start[i] = @intCast(m.start);
        }

        var best_g = std.AutoHashMap(State, usize).init(self.allocator);
        defer best_g.deinit();
        try best_g.put(start, 0);

        var open: std.PriorityQueue(RegionNode, void, regionLessThan) = .empty;
        defer open.deinit(self.allocator);

        try open.push(self.allocator, RegionNode{ .state = start, .g = 0, .f = self.regionHeurisitic(start) });
        while (open.pop()) |node| {
            if (node.g > best_g.get(node.state).?) continue; // stale
            var finished = true;
            for (0..self.mazes.items.len) |i| {
                if (node.state[i] != self.mazes.items[i].target) {
                    finished = false;
                    break;
                }
            }
            if (finished) return node.g; // All robots found shelter

            for (0..4) |dir| {
                var next = node.state;
                for (self.mazes.items, 0..) |m, i| {
                    const pos: usize = node.state[i];
                    const n = switch (dir) {
                        0 => pos - 1,
                        1 => pos + 1,
                        2 => pos - m.width,
                        else => pos + m.width,
                    };
                    if (m.grid[n] != '#') next[i] = @intCast(n); // blocked robots stay put
                }
                // relax: compare g against best_g.get(next), put + push if better
                const g = node.g + 1;
                const old = best_g.get(next);
                if (old == null or g < old.?) {
                    try best_g.put(next, g);
                    try open.push(self.allocator, RegionNode{ .state = next, .g = g, .f = g + self.regionHeurisitic(next) });
                }
            }
        }

        return error.NoAnswer;
    }
};

allocator: std.mem.Allocator,
contents: std.ArrayList(Region),

pub fn init(io: std.Io, allocator: std.mem.Allocator, path: []const u8) !Day10 {
    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(file_contents);

    var contents: std.ArrayList(Region) = .empty;

    var contents_iter = std.mem.splitSequence(u8, file_contents, "\n\n");
    while (contents_iter.next()) |chunk| {
        try contents.append(allocator, try Region.init(allocator, chunk));
    }

    return Day10{
        .allocator = allocator,
        .contents = contents,
    };
}

pub fn deinit(self: *Day10) void {
    for (self.contents.items) |*r| {
        r.deinit();
    }
    self.contents.deinit(self.allocator);
}

pub const Answer = aoc.Answer(usize, usize);

pub fn solve(self: *Day10) !Answer {
    return .{ .part1 = try self.part1(), .part2 = null };
}

/// Multiply together the minimum isntructions to solve each region of the map
fn part1(self: *Day10) !usize {
    var result: usize = 1;
    for (self.contents.items) |*map| {
        result *= try map.solveMap();
    }
    return result;
}

/// Now an instruction applies to all robots in a region and the sequence does
/// not end until all robots are in the shelter after the last instruction.
fn part2(self: *Day10) !usize {
    var result: usize = 1;
    for (self.contents.items) |*map| {
        result *= try map.solveRegion();
    }
    return result;
}

test "Day 10: Part 1" {
    var day10 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day10/2026_10.txt",
    );
    defer day10.deinit();
    try std.testing.expectEqual(48384, try day10.part1());
}

test "Day 10: Part 2" {
    var day10 = try init(
        std.testing.io,
        std.testing.allocator,
        "tests/day10/2026_10.txt",
    );
    defer day10.deinit();
    try std.testing.expectEqual(11424, try day10.part2());
}
