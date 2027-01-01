---
title: "Build Your Own Garbage Collector"
date: 2027-01-01
status: publish
permalink: /build-your-own-garbage-collector
author: "Brad Cypert"
type: blog
images:
  - build-your-own-garbage-collector.webp
image_alt: "An orange root connects by lavender cords to three plum-colored blocks. Two separate lavender blocks remain disconnected from that root, representing unreachable objects."
tags:
  - memory-management
  - garbage-collection
  - zig
description: "How tracing garbage collection works, what makes an object garbage, and how to implement a mark-and-sweep collector in Zig."
ai_assisted: "I used GPT-6.2 to assist in distilling the example implementation, testing it, and producing the initial outline and draft of this article. The accompanying visuals were created with AI assistance."
---

I've spent quite a bit of time thinking about memory management while working on Plum. In my [last article on automatic reference counting](https://www.bradcypert.com/arc-is-pretty-freaking-good/), I talked about why I chose ARC for Plum instead of a tracing garbage collector. But I write a lot of Go, too, and I happen to really like not having to think about when to free my allocations in Go.

Of course, somebody has to think about that problem. And I think it's a pretty interesting problem!

How complicated is it to write a garbage collector? Well, that depends on how good of a garbage collector you want to write. If you've ever done a depth-first search of a graph, you've already got a good handle on the algorithm we'll be implementing today.

We're going to write a single-threaded garbage collector in Zig (I'm using 0.17.1). It'll reclaim unreachable allocations, handle circular references, and decide when to run another collection. And no, we don't have to write an entire programming language!

If you'd rather have the whole `gc.zig` file in front of you while we work through it, here's the [complete implementation and tests](/build-your-own-garbage-collector/gc.zig). Run it with `zig run gc.zig` or `zig test gc.zig`.

## What actually is garbage?

Before we get too excited about writing our garbage collector, we probably need to agree on what constitutes garbage.

Imagine we've allocated two objects, A and B. Our variable references A, and A references B.

```mermaid
flowchart LR
    accTitle: Reachability through a root
    accDescr: A root references object A, which references object B, so both A and B are reachable.
    Root["Root"] --> A["Object A"]
    A --> B["Object B"]
```

Even though our program doesn't have a variable pointing directly at Object B, I'm pretty sure we'd agree that freeing B would be a terrible idea. It's still accessible via A.

Now let's imagine that we also allocate two objects, C and D, which reference each other. There aren't any other references to either of them.

```mermaid
flowchart LR
    accTitle: Reachable objects and an unreachable cycle
    accDescr: The root reaches A and then B. C and D reference each other but have no path from the root, so both can be collected.
    Root["Root"] --> A["Object A"]
    A --> B["Object B"]
    C["Object C"] --> D["Object D"]
    D --> C
```

Now this is interesting! Both C and D have something referencing them, but how would we get to either object from our running program?

Assuming those are all of our program's references, we can free both objects.

This is the idea of *reachability*. We start from a set of references that we know our program has access to (our *roots*) and follow references from those objects to other objects. Every object we encounter is reachable. Anything left over is unreachable.

There's a subtle distinction between whether an object is reachable and whether we're actually going to use it again. If I keep a reference to a gigantic object in a global variable and never access it, the collector will generally keep that object alive. So yes, you can still leak memory in a language with a garbage collector!

If you read my article on ARC, you may have recognized the problem with C and D: simple reference counting can't reclaim a cycle of strong references on its own. Both counts remain nonzero. Our tracing collector doesn't need a special mechanism for cycles because neither object is reachable from a root.

## Building a tiny managed heap

One of the reasons I like Zig for this exercise is that passing allocators around is such a normal part of writing Zig. Our collector will take an allocator and use it to create and eventually destroy objects.

Now, our collector isn't going to manage every allocation in our Zig program. It'll only manage the allocations that we make through the collector itself. Think of what we're building as one little piece of a runtime for a language of our own.

I'm going to give our runtime an admittedly underwhelming type system: integers and pairs. A pair has two optional references to other objects, which is all we need to create shared references, nested objects, and cycles!

```zig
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
```

If you're new to tagged unions, the important thing to understand about `Value` is that we can ask it which of its variants is currently in use. This is really useful for a garbage collector! An integer might happen to contain a bunch of bits that look like a memory address, but we know it's an integer. We only need to look for pointers when we've got a pair.

There are also two fields on `Object` that have nothing to do with its value. `marked` lets us keep track of whether we've visited the object, and `next` allows us to keep a linked list of all the allocations we've made.

Why do we need `next` if our pairs already reference other objects? `left` and `right` tell us about program references; `next` and the collector's `head` are just bookkeeping. They mustn't count toward reachability, or we'd end up keeping garbage alive!

```mermaid
flowchart TD
    accTitle: Program references and allocation bookkeeping
    accDescr: The root references A, whose left and right fields lead to B and C. The collector's head points to D, and dashed next links lead from D to C to B to A. D is in the allocation list but unreachable from the program root.
    Root["Program root"] --> A["A: pair"]
    A -->|left| B["B: integer"]
    A -->|right| C["C: integer"]
    Head["GC.head"] -.-> D["D: integer"]
    D -. next .-> C
    C -. next .-> B
    B -. next .-> A
```

Let's define the collector itself. We'll add to this struct as we go.

```zig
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

    // The remaining methods go here.
};
```

So how do we actually allocate an object? We'll use the backing allocator, but before we do that, let's check if we've accumulated enough objects to warrant a collection. (We'll get to implementing `collect` shortly.)

```zig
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

pub fn newInteger(self: *GC, value: i64) !*Object {
    return self.allocate(.{ .integer = value });
}

pub fn newPair(self: *GC, left: ?*Object, right: ?*Object) !*Object {
    return self.allocate(.{ .pair = .{ .left = left, .right = right } });
}
```

We create an unmarked object, insert it at the head of our list in constant time, and increment our object count. And we still use `try` -- having a garbage collector doesn't magically make allocations infallible.

## Where do we start looking for reachable objects?

We've got a way to allocate objects, but where do we get our roots? In an actual runtime they may come from global variables, stack frames, registers, or other pieces of the runtime.

Tempting as that problem may be, I don't particularly want to get into inspecting Zig's native stack today. Instead, we'll ask the caller to register roots using an array list as a stack:

```zig
pub fn pushRoot(self: *GC, object: *Object) !void {
    try self.roots.append(self.allocator, object);
}

pub fn popRoot(self: *GC) void {
    std.debug.assert(self.roots.items.len != 0);
    _ = self.roots.pop();
}
```

A root isn't a special kind of object. It's a reference to start tracing from. `popRoot` removes the last registered root. Does that mean we've freed the object? Nope! We'll figure out whether it's still reachable on the next collection.

Now consider the following snippet, assuming `gc` is initialized:

```zig
const root = try gc.newPair(null, null);
try gc.pushRoot(root);
root.value.pair.left = try gc.newInteger(42);
```

Why did we call `pushRoot` before allocating the integer? Suppose our threshold is one. Allocating the integer triggers a collection. Our collector has no idea that the Zig variable `root` exists, so without registering it, we'd free the very object whose field we're about to assign. Whoops!

Here's the rule: before an operation that can collect (`newInteger`, `newPair`, or `collect`), every existing managed object we intend to use afterward must be reachable from a registered root. That includes the children passed to `newPair`. Newly allocated objects can either be registered as roots or attached to an already reachable object. Fortunately, `pushRoot` never triggers our collector, even if the backing allocator needs more space for the root list.

With raw Zig pointers, it's up to us to ensure that our roots and child references point to live objects from this collector. Please don't try to root an object you've already freed!

## Step 1: Marking our reachable objects

We've got a heap (of sorts), we've got roots, and now we get to implement the garbage collection algorithm itself! The first phase of *mark and sweep* is a depth-first search of the object graph, starting at our roots.

Here's our marking function:

```zig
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
```

Wait. That's it?

For our purposes, yes! We mark an object and recursively mark anything it references. An integer doesn't reference anything, so we're done once we mark it. `marked` is effectively the visited set we'd usually maintain in a depth-first search.

The first line of that function is particularly important. If we've already marked the object, we immediately return.

Consider what happens when we have a cycle in our graph and A references B, which references A. We'll mark A, then mark B, and then attempt to mark A again. When we get back to A we find that it's already marked, so we stop. Without that check we'd run out of stack space even with a graph made up of only two objects!

This also saves us from repeatedly traversing an object that's referenced by several different objects.

And notice what we're *not* doing in this function: we never look at the `next` field. We're finding reachable objects, not walking the collector's list of allocations. We'll get to that list now!

## Step 2: Sweeping our unreachable objects

Now we know which objects to keep (and which to free). Remember that linked list? This is where it comes in handy.

Let's implement this the way you might normally think about removing nodes from a linked list:

```zig
fn sweep(self: *GC) void {
    var previous: ?*Object = null;
    var current = self.head;

    while (current) |object| {
        const next = object.next;

        if (object.marked) {
            object.marked = false;
            previous = object;
        } else {
            if (previous) |prev| {
                prev.next = next;
            } else {
                self.head = next;
            }

            self.allocator.destroy(object);
            self.object_count -= 1;
        }

        current = next;
    }
}
```

When we encounter an unmarked object, we need to unlink it before destroying it. We keep track of the previous surviving object so we can update its `next` field. If there isn't a previous object, we're removing the head of the list, so we update `self.head` instead. We also save the successor before destroying the current object so we don't need to access freed memory.

```mermaid
flowchart TD
    accTitle: Sweeping an unreachable object from the allocation list
    accDescr: Before sweeping, head points to A, A points to unmarked B, and B points to C. After sweeping, A points directly to C, B has been destroyed, and the marks on A and C have been reset.
    subgraph Before
        direction LR
        H1["head"] --> A1["A: marked"] --> B1["B: unmarked"] --> C1["C: marked"]
    end
    subgraph After
        direction LR
        H2["head"] --> A2["A: mark reset"] --> C2["C: mark reset"]
        B2["B: destroyed"]
    end
```

This works just fine, but both branches of our removal logic are doing essentially the same thing: updating the pointer that references the object we're about to destroy. What if, instead of keeping track of the previous object, we kept track of the location of that pointer?

Here's how we can refactor our implementation:

```zig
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
```

The type of `link` is `*?*Object`: a pointer to an optional object pointer. `link.*` dereferences it, and the `while` loop unwraps the optional into `object`, or stops when it's null.

```mermaid
flowchart LR
    accTitle: A pointer to the pointer slot that references an object
    accDescr: The link variable points to the head field, which is an optional pointer referring to object A. After advancing from A, link can instead point to A's next field, which refers to object B. Writing through link changes the selected pointer slot.
    subgraph Initial["Initially"]
        direction TB
        L1["link: *?*Object"] --> H["head: ?*Object"] --> A1["Object A"]
    end
    subgraph Advanced["After advancing from A"]
        direction TB
        L2["link: *?*Object"] --> N["A.next: ?*Object"] --> B["Object B"]
    end
```

Now we can write `link.* = object.next` whether we're updating `self.head` or a previous survivor's `next` field. If an object survives, we advance to `&object.next`. If we destroy it, we leave `link` where it is: the pointer we just updated already references the next object. And because `link` always points to the head or a surviving object's field, it remains valid after we destroy the current object!

I think this is a pretty neat use of a pointer to a pointer! We've eliminated a special case and a traversal variable. Both versions take O(n) time and O(1) additional space. I'm not doing this for performance; I'd just rather maintain the latter.

If you're coming from reference counting, notice that we're not recursively destroying a freed object's children! They might be reachable by another path. We'll inspect them individually as we sweep. We also reset surviving objects' marks so we can trace them again next time.

## Putting it all together

We've done most of the hard work at this point. Here's what an entire collection looks like:

```zig
pub fn collect(self: *GC) usize {
    const before = self.object_count;
    for (self.roots.items) |root| mark(root);
    self.sweep();
    self.next_collection = @max(self.min_threshold, self.object_count *| 2);
    self.collections += 1;
    return before - self.object_count;
}
```

We have to finish marking from *all* our roots before we sweep. An object unreachable from one root might be reachable from another. And I'm returning the number reclaimed because it's nice to see that the thing we've built is actually doing something!

Why are we setting a threshold for our next collection? Suppose we've just done all that work and found a thousand reachable objects. I'd rather not do it all again just to allocate one more integer! We use twice the number of survivors (or the minimum threshold, if larger) to give ourselves some breathing room. If fewer objects survive next time, the threshold can shrink. `*|` is Zig's saturating multiplication operator, which avoids overflow here.

We're counting objects instead of bytes because all our objects have the same fixed size. And this isn't a cap on memory usage. If our program actually needs a bunch of objects, we can't just free them!

Before we try this out, we need to clean up after ourselves. We're still writing Zig, after all! When we shut down the collector, we can free everything it's allocated, reachable or otherwise.

```zig
pub fn deinit(self: *GC) void {
    while (self.head) |object| {
        self.head = object.next;
        self.allocator.destroy(object);
    }
    self.roots.deinit(self.allocator);
    self.* = undefined;
}
```

Don't copy a `GC` after initialization or mess with its bookkeeping. It owns those allocations, and destroying one copy would leave the other with invalid pointers.

## Let's collect some garbage!

Let's add a `main` function to `gc.zig` and see if this thing actually works. I'm particularly interested in testing the case that simple reference counting struggles with -- a cycle!

```zig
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
```

One little Zig detail: the order of those `defer` statements matters. We need to shut down our collector before asking the debug allocator to check for leaks.

We're allocating four objects: a rooted pair and its integer, plus two pairs (`a` and `b`) that reference each other. We temporarily root `a` while constructing `b` in case collection runs. After popping that root, neither of the last two pairs is reachable.

Run the code with `zig run gc.zig`:

```text
Before collection: 4 objects
Reclaimed: 2; remaining: 2
Reachable integer: 42
After removing the root: reclaimed 2; remaining 0
```

Our collector reclaimed the cycle! And we didn't write a single piece of code specifically for dealing with cycles. We can still access the integer through its pair, and removing that last root lets us reclaim both objects.

Not bad for a linked list and a depth-first search!

## But is it actually automatic?

So far, we've been telling our garbage collector when to collect garbage. Let's write a test that never calls `collect`:

```zig
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;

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
```

We've allocated a thousand garbage integers in addition to the rooted integer, yet we never have more than four managed objects in this workload! Three garbage objects pile up, the next allocation triggers collection, and we start over.

Now, that doesn't mean our process uses only four objects' worth of memory. We've got a root list, allocator bookkeeping, and the native stack. And the allocator may hold onto freed memory instead of returning it to the OS.

The full implementation contains 16 tests, including cycles, shared references, graph mutation, allocation failures, and cleanup. Run them with `zig test gc.zig`. They use `std.testing.allocator` to catch leaks in the collector itself.

## What haven't we implemented?

Does this mean we're ready to compete with the folks working on Go's garbage collector? Absolutely not. :) We've conveniently sidestepped several rather difficult problems.

### Finding roots automatically

Our collector runs automatically, but we've shifted some of the memory management problem to the programmer by asking them to register roots. And that's not quite the experience I want from a garbage-collected language.

An interpreter could scan its global variables, call frames, and operand stack. In a compiled language, we could emit stack maps describing where references are at certain points and coordinate collection with those points. Now the compiler has some work to do, too!

There's an interesting topic I'm glossing over here: precise collectors know which locations contain references, while conservative collectors may keep unreachable objects alive because something looks like a reference to them. Our `Value` tag tells us which fields are references, and the caller tells us our roots.

### Marking can get expensive

I like how approachable `mark` is, but give it a deep enough graph and we'll run out of stack space. Even if we don't, our program is stuck waiting for marking to finish.

We could maintain a worklist of objects that we haven't finished scanning instead of relying on the native call stack. But then we need to think about how we allocate memory for that worklist. Allocating a bunch of memory to collect garbage when memory is already scarce isn't particularly appealing!

How much work are we actually doing? Marking a general graph with `R` root references, `L` reachable objects, and `E` outgoing reference slots costs O(R + L + E). Sweeping visits `N` allocations in O(N) time (excluding the backing allocator's work). Since our objects have at most two children, total traversal is O(R + N). And our recursive marking can use O(L) stack space in the worst case.

### Stopping the world

Our garbage collector runs on the same thread as the code allocating and changing objects (the *mutator*). While we're in `collect`, the mutator can't run. This is a very simple stop-the-world collector.

What if another thread were changing a pair's references while we were marking? We might finish scanning a marked pair, then have the mutator attach an as-yet unmarked object to it. Unless our collector knows about that change, we could sweep something that has become reachable!

This is why collectors that allow marking and mutation to overlap often use write barriers, along with appropriate synchronization, to account for changes to references. I think write barriers warrant an article of their own.

### Other optimizations

We could move objects around to reduce fragmentation or improve locality (and now we'd have to update pointers). We could try generational collection to avoid repeatedly scanning long-lived objects. Heck, we could spend a lot of time just figuring out *when* to collect garbage.

I suspect we could spend considerably more time optimizing our collector than we've spent writing it in the first place.

## Final thoughts

One of the things I love about working on programming languages is that you don't need to implement an entire language to learn something interesting about them. We've built a piece of a runtime using linked lists, graph traversal, and a little pointer manipulation. Now we've got some context for understanding why production runtimes do considerably more work.

And no, I'm not abandoning ARC for Plum! I still really like ARC. But ARC and tracing collection make different trade-offs about how and when we determine what can be freed, and I think there's value in understanding both.

I hope you come away from this article with a better understanding of what happens to a heap allocation in a garbage-collected language once we're done with it. And maybe a little bit of an itch to start building more of your own language runtime, too.

## Further reading

- [The Zig 0.17.1 Language Reference: Memory](https://ziglang.org/documentation/0.17.1/#Memory) — for allocator ownership, memory management, and selecting allocators.
- [A Guide to the Go Garbage Collector](https://go.dev/doc/gc-guide) — a practical introduction to tracing, mark-and-sweep, and balancing memory usage with collector cost.
- [The Green Tea Garbage Collector](https://go.dev/blog/greenteagc) — an interesting example of how memory layout and locality affect the performance of a production tracing garbage collector.
- [ARC is pretty freaking good](https://www.bradcypert.com/arc-is-pretty-freaking-good/) — my earlier article on reference counting, compiler optimizations, and Plum.
