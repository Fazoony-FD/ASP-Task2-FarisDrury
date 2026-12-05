const std = @import("std");
const Fiber = @import("fiber.zig").Fiber;
const Context = @import("fiber.zig").Context;
const swap_context = @import("fiber.zig").swap_context;
const set_context = @import("fiber.zig").set_context;

var global_scheduler: ?Scheduler = null;
var current_fiber: ?*Fiber = null;

pub const Scheduler = struct {
    fibers: std.ArrayList(*Fiber) = .empty,
    context: Context,
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) Scheduler {
        return .{
            .fibers = .empty,
            .context = .{},
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *Scheduler) void {
        self.fibers.deinit(self.allocator);
    }

    pub fn spawn(self: *Scheduler, fiber: *Fiber) !void {
        try self.fibers.append(self.allocator, fiber);
    }

    /// Run fibers until the queue is empty. Supports yield by re-queuing.
    pub fn do_it(self: *Scheduler) void {
        while (self.fibers.items.len > 0) {
            const fiber = self.fibers.orderedRemove(0);
            if (fiber.finished) continue;

            current_fiber = fiber;
            // Swap into the fiber; when it yields or exits it will swap back to us
            swap_context(&self.context, &fiber.context);
            current_fiber = null;
        }
    }

    pub fn fiber_exit(self: *Scheduler) noreturn {
        if (current_fiber) |f| {
            f.finished = true;
        }
        set_context(&self.context);
    }

    pub fn yield(self: *Scheduler) void {
        if (current_fiber) |f| {
            // Re-queue the current fiber so it can be resumed later
            self.fibers.append(self.allocator, f) catch @panic("failed to requeue fiber");
            // Swap back to scheduler; resume will continue after this call
            swap_context(&f.context, &self.context);
        }
    }
};

pub fn initScheduler(allocator: std.mem.Allocator) void {
    global_scheduler = Scheduler.init(allocator);
}

pub fn deinitScheduler() void {
    if (global_scheduler) |*s| s.deinit();
    global_scheduler = null;
}

pub fn spawn(fiber: *Fiber) void {
    if (global_scheduler) |*s| {
        s.spawn(fiber) catch @panic("spawn failed");
    } else @panic("scheduler not initialised");
}

pub fn do_it() void {
    if (global_scheduler) |*s| {
        s.do_it();
    } else @panic("scheduler not initialised");
}

pub fn fiber_exit() noreturn {
    if (global_scheduler) |*s| {
        s.fiber_exit();
    } else @panic("scheduler not initialised");
}

pub fn yield() void {
    if (global_scheduler) |*s| {
        s.yield();
    } else @panic("scheduler not initialised");
}

pub fn get_data() ?*anyopaque {
    if (current_fiber) |f| return f.data;
    return null;
}
