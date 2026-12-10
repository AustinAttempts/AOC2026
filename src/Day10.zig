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
        pub fn solveMaze(self: *Maze) usize {
            _ = self;
            return 0;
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
    pub fn solveMap(self: *Region) usize {
        var min_instructions: usize = 0;
        for (self.mazes.items) |*m| {
            min_instructions += m.solveMaze();
        }
        return min_instructions;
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
    _ = self;
    return .{ .part1 = null, .part2 = null };
}

/// Multiply together the minimum isntructions to solve each region of the map
fn part1(self: *Day10) !usize {
    var result: usize = 1;
    for (self.contents.items) |*map| {
        result *= map.solveMap();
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
