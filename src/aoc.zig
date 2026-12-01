const std = @import("std");

/// The answers for one day. Each day picks the types of its two parts.
/// Leave a part out (null) untill it is solved.
pub fn Answer(comptime Part1: type, comptime Part2: type) type {
    return struct {
        part1: ?Part1 = null,
        part2: ?Part2 = null,
        pub fn format(
            self: @This(),
            writer: *std.Io.Writer,
        ) std.Io.Writer.Error!void {
            try writer.writeAll("Part 1: ");
            try printPart(writer, Part1, self.part1);
            try writer.writeAll("\nPart 2: ");
            try printPart(writer, Part2, self.part2);
        }
    };
}

fn printPart(writer: *std.Io.Writer, comptime T: type, value: ?T) std.Io.Writer.Error!void {
    if (value) |v| {
        try writer.print(spec(T), .{v});
    } else {
        try writer.writeAll("not solved yet");
    }
}

/// Print string as text; everything else with the default formating
fn spec(comptime T: type) []const u8 {
    return if (T == []const u8 or T == []u8) "{s}" else "{any}";
}
