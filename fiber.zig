const std = @import("std");

/// Context structure matching the provided library for x86-64 SysV ABI
pub const Context = extern struct {
    rip: ?*anyopaque = null,
    rsp: ?*anyopaque = null,
    rbx: ?*anyopaque = null,
    rbp: ?*anyopaque = null,
    r12: ?*anyopaque = null,
    r13: ?*anyopaque = null,
    r14: ?*anyopaque = null,
    r15: ?*anyopaque = null,
};

pub extern fn get_context(ctx: *Context) i32;
pub extern fn set_context(ctx: *Context) noreturn;
pub extern fn swap_context(out: *Context, in: *Context) void;

/// Fiber representing a cooperative task with its own stack and context
pub const Fiber = struct {
    context: Context,
    stack: []u8,
    data: ?*anyopaque,
    allocator: std.mem.Allocator,
    finished: bool = false,

    const STACK_SIZE = 16384;

    /// Create a new fiber. Stack is aligned to 16 bytes and the 128-byte red zone is reserved.
    pub fn init(allocator: std.mem.Allocator, entry: *const fn () void, data: ?*anyopaque) !Fiber {
        const stack = try allocator.alloc(u8, STACK_SIZE);
        errdefer allocator.free(stack);

        var sp_usize: usize = @intFromPtr(stack.ptr) + STACK_SIZE;
        sp_usize &= ~@as(usize, 15); // 16-byte alignment
        sp_usize -= 128; // red zone

        const rsp: *anyopaque = @ptrFromInt(sp_usize);

        var ctx = Context{};
        ctx.rip = @ptrCast(@constCast(entry));
        ctx.rsp = rsp;

        return Fiber{
            .context = ctx,
            .stack = stack,
            .data = data,
            .allocator = allocator,
        };
    }

    pub fn initDefault(allocator: std.mem.Allocator, entry: *const fn () void) !Fiber {
        return init(allocator, entry, null);
    }

    pub fn deinit(self: *Fiber) void {
        self.allocator.free(self.stack);
    }

    pub fn getContext(self: *Fiber) *Context {
        return &self.context;
    }

    pub fn get_context(self: *Fiber) *Context {
        return self.getContext();
    }
};

fn dummy() void {}

test "fiber stack alignment" {
    var f = try Fiber.init(std.testing.allocator, dummy, null);
    defer f.deinit();

    const rsp = @intFromPtr(f.context.rsp orelse unreachable);
    try std.testing.expectEqual(@as(usize, 0), rsp & 15);
}
