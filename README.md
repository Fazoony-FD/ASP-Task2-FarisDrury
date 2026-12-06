# Fiber Scheduler (Zig)

**Student:** Faris Drury  
**Student Number:** 23035870

This repository contains my implementation of all three parts of the fiber
scheduler assignment. I use the provided `libcontext.a` library to save and
restore execution contexts, and the project does not create any
operating-system threads.

## File Structure

| File | Purpose |
|------|---------|
| `fiber.zig` | Defines the `Fiber` and `Context` types and the context library functions |
| `scheduler.zig` | Implements the scheduler and the `spawn`, `do_it`, `fiber_exit`, `yield`, and `get_data` functions |
| `task1_context.zig` | Task 1 example that demonstrates `get_context` and `set_context` |
| `task1_stacks.zig` | Task 1 example for the `foo` and `goo` fibers with correctly aligned stacks |
| `example_simple.zig` | Task 2 example that runs two simple fibers |
| `example_data.zig` | Task 2 example that shares an integer between two fibers |
| `task3_yield.zig` | Task 3 example that demonstrates yielding |
| `task3_yield_data.zig` | Task 3 producer/consumer example using `yield` and `get_data` |

## Building

I wrote and tested this solution for the Linux x86-64 environment provided for
the assignment. Before building, make sure Zig is installed and that
`libcontext.a` is available in `/opt/asp/lib`. The context library is specific
to Linux and x86-64, so it will not work on a different architecture.

The examples can be compiled and run with the following commands:

```bash
# Task 1
zig build-exe task1_context.zig -L/opt/asp/lib -lcontext -lc
./task1_context
zig build-exe task1_stacks.zig -L/opt/asp/lib -lcontext -lc
./task1_stacks

# Task 2
zig build-exe example_simple.zig -L/opt/asp/lib -lcontext -lc
./example_simple
zig build-exe example_data.zig -L/opt/asp/lib -lcontext -lc
./example_data

# Task 3
zig build-exe task3_yield.zig -L/opt/asp/lib -lcontext -lc
./task3_yield
zig build-exe task3_yield_data.zig -L/opt/asp/lib -lcontext -lc
./task3_yield_data

# Unit test
zig test fiber.zig
```

## Expected Output

**task1_context**
```
a message
a message
```

**task1_stacks**
```
switching to foo
you called foo
you called goo
```

**example_simple**
```
fiber 1
fiber 2
```

**example_data**
```
fiber 1
fiber 1: 10
fiber 2: 11
```

**task3_yield**
```
fiber 1 before
fiber 2
fiber 1 after
```

**task3_yield_data**
```
producer: setting value to 42
consumer: saw 42
producer: value is now 43
```

## How My Solution Works

- Each fiber gets its own stack. I align the stack to 16 bytes and leave the
  required 128-byte red zone for the System V AMD64 ABI.
- The `spawn` function adds a fiber to the end of the scheduler queue.
- `do_it` processes the queued fibers in first-in, first-out order. It returns
  only after every queued fiber has exited or been completed.
- `fiber_exit` marks the current fiber as finished and switches back to the
  scheduler.
- When `yield` is called, I put the current fiber back into the queue and swap
  control back to the scheduler. The fiber will continue after the `yield`
  call the next time it is run.
- I keep one global scheduler because the public API functions are designed to
  be called directly from within a fiber.
- `get_data` gives a fiber access to the optional pointer supplied when it was
  created. When no pointer is supplied, it returns `null`.

## Testing

I included a unit test in `fiber.zig` that checks that a fiber stack pointer
is 16-byte aligned. It can be run with:

```bash
zig test fiber.zig
```

