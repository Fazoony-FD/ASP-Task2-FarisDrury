const std = @import("std");
const Context = @import("fiber.zig").Context;
const get_context = @import("fiber.zig").get_context;
const set_context = @import("fiber.zig").set_context;

pub fn main() void {
    var x: i32 = 0;
    const volatile_x: *volatile i32 = &x;
    var c = Context{};

    _ = get_context(&c);
    std.debug.print("a message\n", .{});

    if (volatile_x.* == 0) {
        volatile_x.* += 1;
        set_context(&c);
    }
}
