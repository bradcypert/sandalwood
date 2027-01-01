const std = @import("std");

pub const Object = struct {
    marked: bool = false,
    next: ?*Object = null,
    value: Value,
};

pub const Value = union(enum) {
    integer: i64,
    pair: struct {
        left: ?*Object,
        right: ?*Object,
    },
};

/// A single-threaded, non-moving mark-and-sweep collector.
/// Every pointer that will be used after a collection must be reachable
/// from roots. In particular, root new objects before allocating again.
/// All child references and roots must belong to this GC and still be live.
/// Do not copy a GC after initialization or modify Object.marked/next.
pub const GC = struct {
    allocator: std.mem.Allocator,
    head: ?*Object = null,
    roots: std.ArrayList(*Object) = .empty,
    object_count: usize = 0,
    min_threshold: usize,
    next_collection: usize,
    collections: usize = 0,

    pub fn init(allocator: std.mem.Allocator, min_threshold: usize) GC {
        const threshold = @max(1, min_threshold);
        return .{
            .allocator = allocator,
            .min_threshold = threshold,
            .next_collection = threshold,
        };
    }

    pub fn deinit(self: *GC) void {
        while (self.head) |object| {
            self.head = object.next;
            self.allocator.destroy(object);
        }
        self.roots.deinit(self.allocator);
        self.* = undefined;
    }

    /// Register a temporary root. This may allocate native memory, but
    /// it never triggers our collector.
    pub fn pushRoot(self: *GC, object: *Object) !void {
        try self.roots.append(self.allocator, object);
    }

    /// Remove the most recently registered root. Roots are a LIFO stack.
    pub fn popRoot(self: *GC) void {
        std.debug.assert(self.roots.items.len != 0);
        _ = self.roots.pop();
    }

    pub fn newInteger(self: *GC, value: i64) !*Object {
        return self.allocate(.{ .integer = value });
    }

    /// Non-null children must already be reachable from roots because
    /// allocate may collect before creating the new pair.
    pub fn newPair(self: *GC, left: ?*Object, right: ?*Object) !*Object {
        return self.allocate(.{ .pair = .{ .left = left, .right = right } });
    }

    fn allocate(self: *GC, value: Value) !*Object {
        if (self.object_count >= self.next_collection) {
            _ = self.collect();
        }

        const object = try self.allocator.create(Object);
        object.* = .{ .value = value, .next = self.head };
        self.head = object;
        self.object_count += 1;
        return object;
    }

    fn mark(object: *Object) void {
        if (object.marked) return;
        object.marked = true;

        switch (object.value) {
            .integer => {},
            .pair => |pair| {
                if (pair.left) |left| mark(left);
                if (pair.right) |right| mark(right);
            },
        }
    }

    fn sweep(self: *GC) void {
        var link = &self.head;
        while (link.*) |object| {
            if (object.marked) {
                object.marked = false;
                link = &object.next;
            } else {
                link.* = object.next;
                self.allocator.destroy(object);
                self.object_count -= 1;
            }
        }
    }

    /// Collect unreachable objects and return the number reclaimed.
    /// Collection does not allocate, but recursive marking uses the stack.
    pub fn collect(self: *GC) usize {
        const before = self.object_count;
        for (self.roots.items) |root| mark(root);
        self.sweep();
        self.next_collection = @max(self.min_threshold, self.object_count *| 2);
        self.collections += 1;
        return before - self.object_count;
    }
};

pub fn main() !void {
    var allocator: std.heap.DebugAllocator(.{}) = .init;
    defer std.debug.assert(allocator.deinit() == .ok);
    var gc = GC.init(allocator.allocator(), 8);
    defer gc.deinit();

    const root = try gc.newPair(null, null);
    try gc.pushRoot(root);
    root.value.pair.left = try gc.newInteger(42);

    // An unreachable cycle. Local Zig pointers are not GC roots!
    const a = try gc.newPair(null, null);
    try gc.pushRoot(a);
    const b = try gc.newPair(a, null);
    a.value.pair.left = b;
    gc.popRoot();

    std.debug.print("Before collection: {d} objects\n", .{gc.object_count});
    const reclaimed = gc.collect();
    std.debug.print("Reclaimed: {d}; remaining: {d}\n", .{ reclaimed, gc.object_count });
    std.debug.print("Reachable integer: {d}\n", .{root.value.pair.left.?.value.integer});

    gc.popRoot();
    const final_reclaimed = gc.collect();
    std.debug.print("After removing the root: reclaimed {d}; remaining {d}\n", .{ final_reclaimed, gc.object_count });
}

const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;

test "unreferenced allocation is collected" {
    var gc = GC.init(std.testing.allocator, 8);
    defer gc.deinit();
    _ = try gc.newInteger(42);
    try expectEqual(@as(usize, 1), gc.collect());
    try expectEqual(@as(usize, 0), gc.object_count);
    try expect(gc.head == null);
}

test "root survives until removed" {
    var gc = GC.init(std.testing.allocator, 8);
    defer gc.deinit();
    const root = try gc.newInteger(42);
    try gc.pushRoot(root);
    try expectEqual(@as(usize, 0), gc.collect());
    try expectEqual(@as(i64, 42), root.value.integer);
    gc.popRoot();
    try expectEqual(@as(usize, 1), gc.collect());
}

test "transitive reachability through nested pairs" {
    var gc = GC.init(std.testing.allocator, 8);
    defer gc.deinit();
    const root = try gc.newPair(null, null);
    try gc.pushRoot(root);
    const inner = try gc.newPair(null, null);
    root.value.pair.left = inner;
    inner.value.pair.right = try gc.newInteger(42);
    try expectEqual(@as(usize, 0), gc.collect());
    try expectEqual(@as(i64, 42), inner.value.pair.right.?.value.integer);
    try expectEqual(@as(usize, 3), gc.object_count);
}

test "shared child and duplicate roots" {
    var gc = GC.init(std.testing.allocator, 8);
    defer gc.deinit();
    const child = try gc.newInteger(7);
    try gc.pushRoot(child);
    const parent = try gc.newPair(child, child);
    try gc.pushRoot(parent);
    try gc.pushRoot(parent);
    gc.popRoot();
    try expectEqual(@as(usize, 0), gc.collect());
    try expect(parent.value.pair.left.? == parent.value.pair.right.?);
    gc.popRoot();
    try expectEqual(@as(usize, 1), gc.collect());
    try expectEqual(@as(i64, 7), child.value.integer);
}

test "cycles are collected once no longer reachable" {
    var gc = GC.init(std.testing.allocator, 8);
    defer gc.deinit();
    const a = try gc.newPair(null, null);
    try gc.pushRoot(a);
    const b = try gc.newPair(a, null);
    a.value.pair.left = b;
    try expectEqual(@as(usize, 0), gc.collect());
    try expectEqual(@as(usize, 2), gc.object_count);
    gc.popRoot();
    try expectEqual(@as(usize, 2), gc.collect());
    try expectEqual(@as(usize, 0), gc.object_count);
}

test "self-cycle terminates marking and is collected" {
    var gc = GC.init(std.testing.allocator, 8);
    defer gc.deinit();
    const a = try gc.newPair(null, null);
    try gc.pushRoot(a);
    a.value.pair.left = a;
    try expectEqual(@as(usize, 0), gc.collect());
    gc.popRoot();
    try expectEqual(@as(usize, 1), gc.collect());
}

test "sweep unlinks head, consecutive middle and tail objects" {
    var gc = GC.init(std.testing.allocator, 16);
    defer gc.deinit();
    _ = try gc.newInteger(0);
    const first = try gc.newInteger(1);
    try gc.pushRoot(first);
    _ = try gc.newInteger(2);
    _ = try gc.newInteger(3);
    const second = try gc.newInteger(4);
    try gc.pushRoot(second);
    _ = try gc.newInteger(5);
    try expectEqual(@as(usize, 4), gc.collect());
    try expect(gc.head.? == second);
    try expect(second.next.? == first);
    try expect(first.next == null);
    try expectEqual(@as(usize, 2), gc.object_count);
}

test "marks reset and graph mutation changes reachability" {
    var gc = GC.init(std.testing.allocator, 8);
    defer gc.deinit();
    const root = try gc.newPair(null, null);
    try gc.pushRoot(root);
    root.value.pair.left = try gc.newInteger(1);
    try expectEqual(@as(usize, 0), gc.collect());
    try expect(!root.marked);
    const replacement = try gc.newInteger(2);
    root.value.pair.left = replacement;
    try expectEqual(@as(usize, 1), gc.collect());
    try expectEqual(@as(usize, 0), gc.collect());
    try expectEqual(@as(i64, 2), root.value.pair.left.?.value.integer);
    try expect(!replacement.marked);
}

test "automatic collection before allocation preserves rooted operands" {
    var gc = GC.init(std.testing.allocator, 2);
    defer gc.deinit();
    const child = try gc.newInteger(42);
    try gc.pushRoot(child);
    _ = try gc.newInteger(99);
    const parent = try gc.newPair(child, null);
    try gc.pushRoot(parent);
    try expectEqual(@as(usize, 1), gc.collections);
    try expectEqual(@as(usize, 2), gc.object_count);
    try expectEqual(@as(i64, 42), parent.value.pair.left.?.value.integer);
}

test "threshold grows with survivors and shrinks after roots removed" {
    var gc = GC.init(std.testing.allocator, 2);
    defer gc.deinit();
    try gc.pushRoot(try gc.newInteger(1));
    try gc.pushRoot(try gc.newInteger(2));
    _ = try gc.newInteger(3);
    try expectEqual(@as(usize, 4), gc.next_collection);
    gc.popRoot();
    gc.popRoot();
    try expectEqual(@as(usize, 3), gc.collect());
    try expectEqual(@as(usize, 2), gc.next_collection);
}

test "allocation pressure keeps unreachable objects bounded" {
    var gc = GC.init(std.testing.allocator, 4);
    defer gc.deinit();
    const root = try gc.newInteger(42);
    try gc.pushRoot(root);
    for (0..1000) |_| {
        _ = try gc.newInteger(0);
        try expect(gc.object_count <= 4);
    }
    try expect(gc.collections > 0);
    try expectEqual(@as(i64, 42), root.value.integer);
}

test "empty collection and zero threshold" {
    var gc = GC.init(std.testing.allocator, 0);
    defer gc.deinit();
    try expectEqual(@as(usize, 0), gc.collect());
    try expectEqual(@as(usize, 1), gc.next_collection);
    _ = try gc.newInteger(1);
    _ = try gc.newInteger(2);
    try expectEqual(@as(usize, 1), gc.object_count);
}

test "allocation failures leave the collector safe to destroy" {
    var failing = std.testing.FailingAllocator.init(std.testing.allocator, .{ .fail_index = 0 });
    var gc = GC.init(failing.allocator(), 8);
    defer gc.deinit();
    try std.testing.expectError(error.OutOfMemory, gc.newInteger(1));
    try expectEqual(@as(usize, 0), gc.object_count);
    try expect(gc.head == null);
}

test "deinit destroys rooted and unrooted allocations" {
    var gc = GC.init(std.testing.allocator, 8);
    defer gc.deinit();
    try gc.pushRoot(try gc.newInteger(1));
    _ = try gc.newInteger(2);
    // std.testing.allocator reports leaks after deinit if anything was missed.
}

test "failed root registration leaves object collectible" {
    var failing = std.testing.FailingAllocator.init(std.testing.allocator, .{ .fail_index = 1 });
    var gc = GC.init(failing.allocator(), 8);
    defer gc.deinit();
    const object = try gc.newInteger(1);
    try std.testing.expectError(error.OutOfMemory, gc.pushRoot(object));
    try expectEqual(@as(usize, 0), gc.roots.items.len);
    try expectEqual(@as(usize, 1), gc.collect());
}

test "failed allocation after automatic collection leaves a valid heap" {
    var failing = std.testing.FailingAllocator.init(std.testing.allocator, .{ .fail_index = 1 });
    var gc = GC.init(failing.allocator(), 1);
    defer gc.deinit();
    _ = try gc.newInteger(1);
    try std.testing.expectError(error.OutOfMemory, gc.newInteger(2));
    try expectEqual(@as(usize, 1), gc.collections);
    try expectEqual(@as(usize, 0), gc.object_count);
    try expect(gc.head == null);
}
