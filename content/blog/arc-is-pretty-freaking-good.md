---
title: "ARC is pretty freaking good"
date: 2026-11-25
status: publish
permalink: /arc-is-pretty-freaking-good
author: "Brad Cypert"
type: blog
images:
  - arc-reference-counting.png
image_alt: "Two lavender cords connect to a single plum-colored block, representing two references to one allocation."
tags:
  - memory-management
  - arc
description: "How automatic reference counting works, what the compiler does, and why I chose it for Plum."
outline:
  what: "What's the main goal I am trying to convey"
  why: "Why does anyone care?"
  how: "How is whatever I'm teaching used?"
  when: "When should it be used?"
---

Memory management is one of those problems that every programming language has to solve, whether it wants to or not.

If you've spent much time working with different programming languages, you've probably encountered several approaches to managing memory. Go has a garbage collector. Rust uses ownership and borrowing. Zig gives you explicit allocators and makes memory management largely your responsibility.

Each of these approaches has advantages and disadvantages, and I've spent a fair amount of time working with all three.

Recently, I started working on my own language, called [Plum](https://www.plumlang.org). I found myself thinking about memory management from a different perspective than one of the options mentioned above. __What if I wanted the ergonomics of a garbage-collected language without actually needing a garbage collector?__

I wanted to write code that felt natural, where I could create values, pass them between functions, and _generally_ not think about when I needed to free them. At the same time, I wanted to avoid requiring a garbage collector to periodically trace through the heap looking for unreachable objects. I wanted a language that I can build a kernel in. I wanted a language that I could program microcontrollers in. I wanted a lot.

But I most importantly didn't want to ask people to fuss with another borrow checker (and lord knows my implementation wouldn't be as good as Rust's).

This led me to Automatic Reference Counting. Now, this isn't some particularly novel idea -- Swift uses ARC, and Nim has both ARC and ORC. ORC is Nim's default and adds cycle collection to reference counting. In fact, reference counting has been around for decades (I was just cutting my teeth on software engineering when Obj-C introduced ARC)!

So, I had a bit of experience with reference counting, but I didn't really know how it worked under the hood, so I started digging into it, especially around how compilers can optimize it. It became very interesting very fast.

So I'm going to share some of that today. We're going to talk about ARC, how it works, what the compiler actually does to make it possible, and why I ultimately chose it as the foundation for memory management in Plum. By the end of this article, I'm hopeful that you'll be as excited about ARC as I am.

## A Quick Refresher on Memory Management

Before we get into ARC, I think it's worth briefly discussing the problem we're trying to solve.

When our program allocates memory on the heap, that memory needs to be reclaimed eventually. Otherwise, the program will continue accumulating allocations until it runs out of memory or until it terminates (either on its own, or if the OS terminates it).

In a language like C, we might allocate memory using `malloc` and later release it using `free`.

```c
int *value = malloc(sizeof(int));
*value = 42;

printf("%d\n", *value);

free(value);
```

There's nothing particularly complicated about this example. We allocate some memory, use it, and free it when we're finished. But this is an example from a blog post you're reading, and real programs rarely stay this simple.

What happens when we pass that pointer into another function? What if that function stores the pointer somewhere? What if two different objects reference the same allocation?

Suddenly, determining exactly when an allocation can be freed becomes much more challenging.

If we free the memory too early, we introduce a use-after-free bug. If we free it twice, we introduce a double-free bug. And if we just completely forget to free it, we're leaking memory.

Languages have taken several different approaches to solving this.

- Tracing garbage collection allows the runtime to determine which objects are reachable and reclaim those that aren't. This is the approach used by languages like Go and Java.

- Ownership systems, such as Rust's memory management system, use compile-time rules to determine who owns a value and when it can be destroyed. These can provide excellent guarantees without needing a tracing collector, although they introduce constraints that developers must understand, satisfy, and sometimes get extremely frustrated dealing with (speaking from experience).

- Explicit memory management, as seen in languages like C and Zig, puts more responsibility directly into the programmer's hands.

And then there's reference counting.

Reference counting takes a relatively straightforward approach. Instead of periodically determining which objects are still reachable, we maintain information about how many owners an object currently has. When there are no more owners, that object can be reclaimed. That's really the fundamental idea behind ARC.

## What is Reference Counting?

Let's imagine that we allocate an object on the heap.

Alongside that object, we maintain a reference count. This is typically stored in some metadata associated with the allocation. When the object is initially allocated, its reference count starts at one. This is because whoever created the object owns that first reference to it.

Now imagine we create another owning reference to that same object -- the count would then become two! If one of those owners stops referencing the object, the count decreases to one.

When the final owner releases its reference, the count reaches zero and we can safely reclaim the allocation.

```mermaid
flowchart TD
    accTitle: Reference count from two to zero
    accDescr: A and B point to the same allocation. B releases its reference, leaving A as the only owner. When A releases its reference, the count reaches zero and the allocation is freed.
    A --> Shared["Shared allocation · count 2"]
    B --> Shared
    Shared -->|B releases| One["Same allocation · count 1"]
    One -->|A releases| Zero["Allocation freed · count 0"]
```

Both A and B own references to the same allocation

Let's consider a simplified implementation in C:

```c
typedef struct {
  int ref_count;
  int value;
} Object;

void retain(Object *obj) {
  obj->ref_count++;
}

void release(Object *obj) {
  obj->ref_count--;

  if (obj->ref_count == 0) {
    free(obj);
  }
}
```

This is a very basic implementation. I'm ignoring a lot of very difficult problems here like concurrency, allocation failures, nested objects, and more but hopefully you get the idea.

Every time we create another owner, we increment the count. Every time an owner relinquishes its reference, we decrement it.

Once the count reaches zero, there's nobody left who owns the object and we can free it.

Now, there's an important distinction between a pointer and an owning reference. A borrowed pointer might temporarily access an object without incrementing its count, provided something else can guarantee that the object remains alive. Oof. Now things are complicated again. We'll come back to that though!

## What about objects containing other objects?

So far, we've only discussed an object containing a single integer. But what happens when an object contains references to other heap allocations?

Imagine we have a `Person` containing a reference-counted `String`.

When the final reference to our Person disappears, we can't simply free the memory occupied by the Person itself -- We also need to release the reference it owns for that String.

To complicate things further, that String may have other owners, so we can't assume it should be freed immediately. Instead, destruction becomes recursive in terms of ownership:

1. Decrement the person's reference count.
2. If it reaches zero, release the references owned by that person.
3. If any of those references reach zero, release the owned references, too.
4. Finally, reclaim the person's allocation.

This is a very important property of reference counting: Reclaiming one object may cause other objects to be reclaimable.

## Making Reference Counting Automatic

At this point, we have a super-basic-rudimentary-please-dont-use-this reference-counting system. But there's still a problem.  We have to remember to call retain and release ourselves.

We've made the memory-management problem easier to reason about, but we haven't actually eliminated the responsibility from the developer. In fact, I think we've made things _more_ dangerous because memory management isn't something they have to continually reason about like in the case of C or Zig. So how do we make this safer?

Well, we make it automatic! This is where the _automatic_ of automatic reference counting comes in!

Instead of asking someone to manually maintain reference counts, we let the compiler do it for them.

Consider this pseudocode:

```ts
let a = create_person("Brad")
let b = a

print(a.name)
print(b.name)
```

There are two bindings that reference the same person. We want both bindings to be valid for as long as they're needed, and we want the memory to be reclaimed once neither binding needs the object.

A naive conceptual translation might look like this:

```ts
a = create_person("Brad") // refcount = 1

retain(a)                 // refcount = 2
b = a

print(a.name)
print(b.name)

release(a)                // refcount = 1
release(b)                // refcount = 0, free!
```

The programmer would write the first example and the compiler is responsible for producing the necessary ownership operations represented in the second example.

There are two things worth noting here.

First ARC doesn't necessarily require a separate runtime periodically scanning the heap. The compiler inserts reference-counting operations and the generated program performs them as part of its normal execution.

Second, this translation is deliberately naive!

A sufficiently capable compiler may realize that creating two names doesn't require maintaining two separate owning references. If it can safely transfer ownership or borrow the value, it may be able to eliminate some of these operations entirely!

And this is where ARC starts getting _really_ interesting!

## What does the Compiler Actually Do?

If you ask a fairly knowledgeable software person what ARC does, they'll probably say something like "The compiler automatically inserts retains and releases". Now, that is true, but I think it glosses over the most interesting part of the entire system.

Where does the compiler insert those operations? How does it know when a value is no longer needed? And how does it avoid incrementing and decrementing reference counts unnecessarily?

I'm glad you asked. Let's dig into it :)

### Step 1: Understanding Which Values Need Management

It's important to realize that not every value requires reference counting. An integer stored directly into a register doesn't necessarily need any heap allocation or ownership bookkeeping. Neither does a boolean or another trivially copied value.

On the other hand, a heap-allocated string, array, closure, or structure containing heap references may require some kind of memory management.

The compiler's type information tells it which values are trivial and which values have ownership requirements.

This is one of the reasons that ARC works particularly well when it's integrated into a compiler rather than bolted onto an existing language.

The compiler already knows the types of our expressions. It knows when we're creating values, passing them into functions, returning them, and storing them inside of other objects. This gives us a tremendous amount of data to work with.

### Step 2: Tracking Ownership Through the Program

Next, the compiler needs to understand how ownership flows through our code.

There are a few important operations to consider:

- __Creating a value__ produces an owned reference.
- __Copying an owning reference__ _may_ require incrementing the reference count.
- __Moving a reference__ transfers ownership without creating another owner.
- __Borrowing a reference__ allows temporary access while another owner keeps the object alive.
- __Dropping a reference__ releases ownership, potentially destroying the object.

Let's look at an example:

```ts
let person = create_person("Brad")

print_person(person)

print("Finished!")
```

If `print_person` only needs to _borrow_ the person, the compiler doesn't need to create an additional owner just to call the function. Conceptually, the compiler could lower the program into something like this:

```ts
person = create_person("Brad")

borrow person
print_person(person)
end_borrow person

release(person)
print("Finished!")
```

Notice that we're releasing the person before the final print statement. Why are we able to do this? Great question! It's because we never use `person` again after ending the borrow.

This brings us to one of the most important compiler concepts for ARC: __last-use analysis__.

### Step 3: Finding the Last Use of a Value

In a traditional scope-based mental model, we might expect a value to be destroyed when execution reaches the end of the block where it was declared. But that's not necessarily the earliest point at which its memory can safely be reclaimed.

Consider:

```ts
let person = create_person("Brad")
print_person(person)
do_something_expensive()
```

The person value isn't used by `do_something_expensive`. If the language's lifetime rules allow it, the compiler can release its owning reference right after `print_person`.

The allocation itself sticks around until the last owner lets go. If this was the last owning reference, the allocation can be reclaimed before the expensive operation even starts.

At a high level, liveness analysis answers this one simple question: __Could this value still be used along any path through the program?__

If the answer is no, and the compiler currently owns the reference, it can release that ownership.

Of course, things get more interesting once we start introducing fundamental programming concepts like branches and loops.

Consider this:

```ts
let person = create_person("Brad")

if condition {
  print_person(person)
} else {
  log_person(person)
}

continue_work()
```

The compiler has to understand that either branch may use the object. It __cannot__ release the reference before the conditional, because either branch might need it.

Instead, a simple strategy is to release the object after the branches converge, once neither execution path needs it.

For an owned reference, the resulting control flow might conceptually look like this:

```ts
person = create_person("Brad")

if condition {
    print_person(person)
} else {
    log_person(person)
}

release(person)

continue_work()
```

A more sophisticated compiler may place releases differently when it can prove doing so is safe. The important rule is that ownership must be accounted for correctly on every possible execution path.

This includes things like early returns, pattern matching, loops, and function calls.

A mistake here could mean freeing a value too early or leaking it entirely (which is no bueno!).

If this sounds a little bit like the kind of analysis a borrow checker performs, that's because there is some overlap in the information being tracked for both processes here.

But there is an important difference in what we're asking the programmer to do! A Rust-style ownership system uses compile-time restrictions to enforce specific rules about how ownership and borrowing can be expressed.

Rust supports shared ownership too, through types like `Rc<T>` and `Arc<T>` that you opt into explicitly. In Plum, the compiler generates the reference-count operations for ordinary heap values so they can be shared.

That means we're willing to pay some runtime cost in exchange for a different programming experience.

For another interesting example of ownership analysis in a real compiler, take a look at [Swift's Ownership SSA documentation](https://github.com/swiftlang/swift/blob/main/docs/SIL/Ownership.md). Swift represents ownership explicitly in its intermediate representation and verifies that owned values are consumed correctly along control-flow paths.

### Step 4: Handling Function Calls and Return Values

Functions introduce another interesting problem.

Suppose we have:

```ts
let create_message(): String = {
  let message = build_message();
  return message
}
```

We construct a string inside the function and return it. Clearly, we can't release the string before returning it. The caller needs to receive a valid object, after all. One approach would be to increment the reference count before returning and decrement the local reference afterward.

But why do that?

The caller is going to become the owner of the result, and the local binding doesn't need to retain ownership. Instead, we can transfer the existing ownership from the function to its caller.

Conceptually:

```ts
message = build_message() // refcount = 1
return_move(message)      // ownership transfer
```

No additional increment is necessary.

This is an extremely important optimization because functions are everywhere, and almost every developer I've ever met has, at one point in time, decided that factory functions are a good thing (whether they still agree with that or not!).

If every function call required unnecessary reference-count increments and decrements, ARC would introduce considerable overhead.

A well-designed ownership model can define whether parameters and return values are borrowed, copied, or transferred.

The compiler can then eliminate much of the bookkeeping that a naive implementation would generate.

### Step 5: Optimizing Away Reference-Count Operations

At this point, our compiler can produce correct code with automatic reference counting. But, as I'm sure we're all aware, correct doesn't necessarily mean efficient!

Imagine our compiler generates something like this:

```ts
retain(person)
inspect(person)
release(person)
```

If inspect only borrows the value, the original owner remains alive, and nothing else requires an additional owner, the compiler may just be able to remove both operations. The result could become:

```ts
inspect(person)
```

That's a pretty significant improvement! We've gone from two reference-count operations to zero without changing the behavior of the program!

Now imagine this happening across thousands of function calls. This is why optimizing ARC is about more than just making increments and decrements fast.

Often, __the best reference-count operation is the one we never have to perform__!

There are several common opportunities for optimization:

- __Retain/Release elimination__: Removing operations that provably cancel one another.
- __Ownership forwarding__: Transfer an existing owner rather than creating a temporary new owner.
- __Borrowing__: Access values without incrementing their reference count when an existing owner guarantees their life.
- __Last-use release placement__: Avoid holding references longer than necessary.
- __Inlining and interprocedural analysis__: Expose opportunities that aren't obvious when function bodies are considered independently

Not every ARC compiler performs all of these optimizations (at the time of writing, Plum sure as heck doesn't), and the exact results depend heavily on the implementation.

But overall, the goal is the same: preserve correct ownership while minimizing runtime bookkeeping.

Apple has a useful presentation called [ARC in Swift: Basics and Beyond](https://developer.apple.com/videos/play/wwdc2021/10216/) that walks through how the Swift compiler inserts and optimizes reference-count operations.

## Reference Counting Also Enables Some Interesting Optimizations

So far, we've largely discussed ARC as a way to manage object lifetimes but reference counts can provide useful information for another problem: determining whether an existing allocation can safely be reused. And to be honest, _this_ is the part that gets me so personally excited about ARC and the work that I'm doing with Plum.

Imagine we have an immutable array:

```ts
let numbers = [1,2,3]
let updated = numbers.push(4)
```

In a purely functional programming model, we expect push to produce a new array rather than modifying an existing one. This means that the original value must remain unchanged and available. But what if the original array was never used again?

For example:

```ts
let grow(numbers: Array[Int]): Array[Int] =
  numbers.push(4)
```

When the function returns, its original numbers parameter isn't needed anymore. If the array has no other owners, why couldn't we just reuse the existing allocation instead of creating another?

From the caller's perspective, the result is indistinguishable from allocating a new array and copying everything into it.

As long as there are no other observers of the original allocation, updating it in place can preserve the expected value semantics.

That is an immensely powerful optimization!

And reference counting gives us a way to determine whether an allocation is uniquely owned. If the reference count is one, and the compiler has correctly transferred the owning reference into the operation, the object has no other owners that could observe the update.

This doesn't guarantee that the allocation has enough capacity to hold the updated value, but it does establish an important part of the safety argument.

If the reference count is greater than one, however, we need to preserve the original value for the other owners. The operation can fall back to allocating new storage.

This makes it possible to write code that looks functional while performing some updates in place.

## An Example from Plum

Plum uses reference counting alongside of reuse analysis, so this is a particularly important part of its memory model.

There's a test in the Plum repository that illustrates the safety of this approach:

```ts
struct P { x: Int, y: Int }

let bump (p: P): P =
    P { x: p.x + 1, y: p.y }

let main (): Unit = {
    let a = P { x: 1, y: 2 };
    let b = bump(a);

    println(a.x.to_string().concat(" ").concat(b.x.to_string()))
}
```

The expected output here is `1 2`. That might not look particularly exciting, but there's something important happening. Inside bump, the compiler can identify the old value as a potential candidate for storage reuse because the parameter is no longer needed after constructing its replacement. However, the caller still owns a reference through `a`.

This means the allocation isn't uniquely owned.

The runtime reference-count check prevents the compiler-generated reuse operation from overwriting the original value. If it didn't, updating `b` could accidentally change the value observed through `a`, violating the language's value semantics.

When the original allocation really is uniquely owned, the compiler-generated operation can instead reuse its storage, provided the allocation is suitable for the new value.

This combination of compile-time last-use analysis and runtime uniqueness checks is one of my favorite aspects of this entire approach. The compiler doesn't always need to prove that an allocation is uniquely owned ahead of time. It can recognize that reuse might be possible and check whether it's safe when the program executes.

You can find the full example in [Plum's reuse_aliased test](https://github.com/bradcypert/plum/blob/main/bootstrap/exec_corpus/reuse_aliased/main.plum).

It's also important to distinguish these ideas: reference counting provides ownership information, while reuse analysis is an additional optimization built on top of that information. ARC by itself doesn't automatically make functional updates happen in place.

## ARC Isn't Free

ARC does have limitations (software is all about trade-offs, is it not?).

The most well-known problem with reference counting is reference cycles. Imagine that two objects reference each other:

```mermaid
flowchart LR
    accTitle: A and B form a reference cycle
    accDescr: A and B each hold an owning reference to the other. With no outside references, both counts stay at one, so neither object can be freed by reference counting.
    A["Object A · count 1"] -->|owns| B["Object B · count 1"]
    B -->|owns| A
```

Even if nothing else in the program references either object, both reference counts remain at one. Object A keeps Object B alive, which keeps Object A alive. Neither object can be reclaimed through ordinary reference counting because neither count ever reaches zero.

And... that's a memory leak!

This is a fundamental limitation of _simple_ reference counting, not just a compiler optimization that we haven't discovered yet.

Languages have different strategies for handling this problem. Swift provides weak  and unowned references so developers can express relationships that shouldn't keep objects alive. CPython combines reference counting with a separate cyclic garbage collector.

Another approach is to make reference cycles harder to create in the first place (that's the direction Plum takes).

Ordinary Plum values use immutable value semantics, while shared mutable references are introduced explicitly through `Ref[T]`. You can use a `Ref[T]` to build a graph with cycles.

Channels can form cycles, too. A Plum channel can queue a message that contains its own receiver. The unread message keeps the receiver alive, and the receiver keeps the queue alive, even after the sender and any outside references to the receiver are gone.

```plum
struct Message { receiver: Receiver[Message] }

let main (): Unit = {
    let (sender, receiver) = channel[Message]();
    sender.send(Message { receiver: receiver });
    ()
}
```

Personally, I think reducing the places where a problem can exist is a pretty reasonable language-design strategy.

## Reference-Count Updates Have a Cost

Every reference-count increment and decrement is work. At minimum, we're modifying some metadata associated with an object. Those operations consume instructions and they can also introduce memory traffic.

And of course, things become more complicated when you introduce concurrency.

If multiple threads can modify the same object's reference count, the implementation needs an appropriate synchronization strategy. Atomic operations can make this safe, but they introduce costs of their own, particularly when a heavily shared object experiences contention.

Plum's current LLVM runtime uses atomic reference-count operations because heap values can cross thread boundaries through task captures and channel payloads. This is a cost of a design detail for Plum, but I want to acknowledge this cost and not try to bury it.

## Releasing Memory Can Still Be Expensive

Another point that's easy to overlook is that ARC doesn't guarantee every memory-management operation is cheap. Imagine a long linked list where every node owns the next node. Releasing the final reference to the head may cause the first node to be destroyed, which releases the second node, which releases the third node... and so on.

One reference-count decrement can trigger the destruction of a substantial object graph, which means ARC can still experience latency spikes.

It doesn't need to periodically trace the heap, but it can still perform a significant amount of cleanup during ordinary program execution.

So when I describe ARC as providing more predictable memory behavior, I'm mostly talking about the absence of a tracing-collector cycle and the relationship between ownership changes and reclamation. I am not claiming that reference-counted programs have guaranteed constant-time memory management. Those are very different things.

## Why I Chose ARC for Plum

When I started thinking seriously about what kind of memory model Plum should use, I had a few priorities.

I wanted a language that felt like a modern ML-family language.

I wanted type inference, algebraic data types, pattern matching, expressive functions, and ordinary-looking immutable values.

I also wanted native compilation, straightforward C interoperability, and a runtime model that didn't require a tracing garbage collector.

But perhaps, most importantly, I didn't want developers to spend a significant amount of their time reasoning about ownership just to write otherwise straightforward code.

That gave me several options, and none of them were perfect.

ARC offered a combination of properties that aligned with Plum's goals. It allows the compiler to manage object lifetimes automatically, provides reclamation without a tracing collector, and gives us opportunities to optimize immutable updates through uniqueness-based reuse.

## Final Thoughts

When I first started looking at ARC, I thought of it primarily as a relatively simple alternative to tracing garbage collection. Increment a count when an object gains an owner, decrement it when the owner goes away, and free the memory when the count reaches zero.

But what I find most interesting about ARC isn't the reference counter itself. It's what happens when we combine that simple mechanism with a compiler that understands ownership, last uses, control flow, and opportunities for storage reuse.

Suddenly, we're not just automatically freeing memory. We're allowing folks to write code at a higher level of abstraction while the compiler handles many of the details required to make that code reasonably efficient. I think that's a compelling place for a programming language to be.

Would I say that ARC is perfect? Absolutely not. But for Plum, it offered a combination of ergonomics, runtime behavior, and compiler optimization opportunities that I feel can help me develop a language that checks all the boxes I wanted checked and is a joy to work with.

## Further Reading

If you're interested in exploring ARC and compiler-managed ownership more in depth, these are some excellent starting points:

- [ARC in Swift: Basics and Beyond](https://developer.apple.com/videos/play/wwdc2021/10216/) - Apple's explanation of automatic reference counting, compiler-generated ownership operations, and object lifetimes.
- [Clang's Automatic Reference Counting Spec](https://clang.llvm.org/docs/AutomaticReferenceCounting.html) - A detailed specification of ARC semantics and optimization rules for Objective-C
- [Swift Ownership SSA](https://github.com/swiftlang/swift/blob/main/docs/SIL/Ownership.md) - A deeper examination of how ownership information is represented and verified inside a compiler.
- [Perceus: Garbage Free Reference Counting with Reuse](https://doi.org/10.1145/3453483.3454032) - The research paper exploring precise reference counting and functional-but-in-place optimization.
- [Plum, on Github](https://github.com/bradcypert/plum) - Plum's implementation, compiler, and memory-management tests.
