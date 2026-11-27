---
title: "Go Methods and When to Use a Pointer Receiver"
date: 2019-06-30
status: publish
permalink: /go-receiver-function
author: "Brad Cypert"
excerpt: ""
type: blog
id: 1619
images:
  - cell-tower-cellphone-masts-clouds-270286.jpg
category:
  - Go
tags:
  - go
description: "See how Go's value and pointer receivers affect mutation, and why a method call can compile when passing the same value to an interface fails."
---

Go puts a method's receiver between `func` and the method name. In `func (c *Counter) Increment()`, `c` is the name we'll use inside the method and `*Counter` is its receiver type. So what does that little `*` buy us?

## Which counter are we changing?

```go
package main

import "fmt"

type Counter struct {
	n int
}

func (c Counter) IncrementCopy() {
	c.n++
}

func (c *Counter) Increment() {
	c.n++
}

func (c Counter) Value() int {
	return c.n
}

func main() {
	var c Counter
	c.IncrementCopy()
	fmt.Println(c.Value()) // 0
	c.Increment()
	fmt.Println(c.Value()) // 1
}
```

A value receiver gets a copy of the value. `IncrementCopy()` changes that copy's `n`, and the caller's counter stays at zero. `Increment()` takes a pointer, so it can change the caller's counter. One wrinkle with structs is that two copies can still share the data behind a slice or map field. Here `n` is just an `int`, so the copy is easy to see. [A Tour of Go on methods and pointers](https://go.dev/tour/methods/4)

## Why the call works and the interface assignment fails

Look back at `c.Increment()`. We declared `c` as a `Counter`, and the method wants a `*Counter`. Go can take the address of this local variable, so the call is shorthand for `(&c).Increment()`. When we assign a value to an interface, the compiler checks the value's type and its method set. Add these declarations next to `Counter`.

```go
type Incrementer interface {
	Increment()
}

var _ Incrementer = (*Counter)(nil) // Compiles.
// var _ Incrementer = Counter{}  // Try uncommenting this line.
```

`Counter`'s method set contains its value-receiver methods. `*Counter`'s method set contains both kinds, so passing `&c` into a function that takes `Incrementer` works. I'd look for this distinction when a method call works in `main` and the same variable gets rejected as soon as I pass it to another function. [Go's method-set rules](https://go.dev/wiki/MethodSets) · [How Go interfaces work](/how-golang-interfaces-work/)
