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
    const dp = get_data();
    if (dp) |p| {
        const val: *i32 = @ptrCast(@alignCast(p));
        std.debug.print("fiber 1: {}\n", .{val.*});
        val.* += 1;
    }
    fiber_exit();
}

fn func2() void {
    const dp = get_data();
    if (dp) |p| {
        const val: *i32 = @ptrCast(@alignCast(p));
        std.debug.print("fiber 2: {}\n", .{val.*});
    }
    fiber_exit();
}

pub fn main() !void {
    const allocator = std.heap.page_allocator;

    initScheduler(allocator);
    defer deinitScheduler();

    var d: i32 = 10;
    const dp: ?*anyopaque = &d;

    var f1 = try Fiber.init(allocator, func1, dp);
    defer f1.deinit();
    var f2 = try Fiber.init(allocator, func2, dp);
    defer f2.deinit();

    spawn(&f1);
    spawn(&f2);

    do_it();
}
