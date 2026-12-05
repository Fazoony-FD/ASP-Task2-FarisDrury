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

fn producer() void {
    const dp = get_data();
    if (dp) |p| {
        const val: *i32 = @ptrCast(@alignCast(p));
        std.debug.print("producer: setting value to 42\n", .{});
        val.* = 42;
        yield();
        std.debug.print("producer: value is now {}\n", .{val.*});
    }
    fiber_exit();
}

fn consumer() void {
    const dp = get_data();
    if (dp) |p| {
        const val: *i32 = @ptrCast(@alignCast(p));
        std.debug.print("consumer: saw {}\n", .{val.*});
        val.* += 1;
    }
    fiber_exit();
}

pub fn main() !void {
    const allocator = std.heap.page_allocator;

    initScheduler(allocator);
    defer deinitScheduler();

    var shared: i32 = 0;
    const dp: ?*anyopaque = &shared;

    var f_prod = try Fiber.init(allocator, producer, dp);
    defer f_prod.deinit();
    var f_cons = try Fiber.init(allocator, consumer, dp);
    defer f_cons.deinit();

    spawn(&f_prod);
    spawn(&f_cons);

    do_it();
}
