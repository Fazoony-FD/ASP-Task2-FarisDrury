const std = @import("std");
const Fiber = @import("fiber.zig").Fiber;
const scheduler = @import("scheduler.zig");
const spawn = scheduler.spawn;
const do_it = scheduler.do_it;
const fiber_exit = scheduler.fiber_exit;
const get_data = scheduler.get_data;
const initScheduler = scheduler.initScheduler;
const deinitScheduler = scheduler.deinitScheduler;

fn func1() void {
    std.debug.print("fiber 1\n", .{});
    fiber_exit();
}

fn func2() void {
    std.debug.print("fiber 2\n", .{});
    fiber_exit();
}

pub fn main() !void {
    const allocator = std.heap.page_allocator;

    initScheduler(allocator);
    defer deinitScheduler();

    var f1 = try Fiber.init(allocator, func1, null);
    defer f1.deinit();
    var f2 = try Fiber.init(allocator, func2, null);
    defer f2.deinit();

    spawn(&f1);
    spawn(&f2);

    do_it();
}
