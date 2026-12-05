const std = @import("std");
const Context = @import("fiber.zig").Context;
const set_context = @import("fiber.zig").set_context;

var context_goo: Context = .{};

fn foo() void {
    std.debug.print("you called foo\n", .{});
    set_context(&context_goo);
}

fn goo() void {
    std.debug.print("you called goo\n", .{});
    std.process.exit(0);
}

pub fn main() !void {
    const allocator = std.heap.page_allocator;

    const stack_size = 4096;

    // foo stack
    const foo_stack = try allocator.alloc(u8, stack_size);
    defer allocator.free(foo_stack);
    var sp_foo: usize = @intFromPtr(foo_stack.ptr) + stack_size;
    sp_foo &= ~@as(usize, 15);
    sp_foo -= 128;

    var c_foo = Context{};
    c_foo.rip = @ptrCast(@constCast(&foo));
    c_foo.rsp = @ptrFromInt(sp_foo);

    // goo stack
    const goo_stack = try allocator.alloc(u8, stack_size);
    defer allocator.free(goo_stack);
    var sp_goo: usize = @intFromPtr(goo_stack.ptr) + stack_size;
    sp_goo &= ~@as(usize, 15);
    sp_goo -= 128;

    context_goo.rip = @ptrCast(@constCast(&goo));
    context_goo.rsp = @ptrFromInt(sp_goo);

    std.debug.print("switching to foo\n", .{});
    set_context(&c_foo);

    // Unreachable if set_context works
    std.debug.print("switching to goo\n", .{});
    set_context(&context_goo);
}
