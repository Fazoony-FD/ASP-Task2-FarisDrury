# Fiber Scheduler (Zig)

**Student:** Faris Drury  
**Student Number:** 23035870

Complete implementation of the Fiber Scheduler assignment.

## File Structure

| File | Purpose |
|------|---------|
| `fiber.zig` | `Fiber` type + `Context` definitions and externs |
| `scheduler.zig` | `Scheduler` with spawn / do_it / fiber_exit / yield / get_data |
| `task1_context.zig` | Task 1 – basic get_context / set_context example |
| `task1_stacks.zig` | Task 1 – foo/goo with correct SysV stack setup |
| `example_simple.zig` | Task 2 – simple two-fiber example |
| `example_data.zig` | Task 2 – shared data pointer example |
| `task3_yield.zig` | Task 3 – yield example |
| `task3_yield_data.zig` | Task 3 – yield + get_data producer/consumer |

## Building

Build and run these programs on the assignment Linux environment, where the provided System V context library is installed at `/opt/asp/lib`. Zig follows each root file's `@import` declarations, so list only the root source file in each command.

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

## Design Notes

- Every fiber receives a private stack that is 16-byte aligned and has the 128-byte red zone reserved (System V AMD64 ABI).
- `do_it` uses `swap_context` so that both `fiber_exit` and `yield` can return control to the scheduler.
- On `yield` the current fiber is placed back on the queue before the context swap, so it will be resumed later.
- A global scheduler is used so the C-style API functions can be called from inside fibers.
- `get_data` returns the optional pointer that was passed when the fiber was created.

## Testing

- Unit test in `fiber.zig` verifies stack alignment.

