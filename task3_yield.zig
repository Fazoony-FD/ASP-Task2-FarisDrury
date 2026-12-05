const std = @import("std");
const Fiber = @import("fiber.zig").Fiber;
const scheduler = @import("scheduler.zig");
const spawn = scheduler.spawn;
const do_it = scheduler.do_it;
const fiber_exit = scheduler.fiber_exit;
const yield = scheduler.yield;
const get_data = scheduler.get_data;
const initScheduler = scheduler.initScheduler;
const deinitScheduler = scheduler.deinitScheduler;

fn f1() void {
    std.debug.print("fiber 1 before\n", .{});
    yield();
    std.debug.print("fiber 1 after\n", .{});
    fiber_exit();
}

fn f2() void {
    std.debug.print("fiber 2\n", .{});
    fiber_exit();
}

pub fn main() !void {
    const allocator = std.heap.page_allocator;

    initScheduler(allocator);
    defer deinitScheduler();

    var fiber1 = try Fiber.init(allocator, f1, null);
    defer fiber1.deinit();
    var fiber2 = try Fiber.init(allocator, f2, null);
    defer fiber2.deinit();

    spawn(&fiber1);
    spawn(&fiber2);

    do_it();
}
