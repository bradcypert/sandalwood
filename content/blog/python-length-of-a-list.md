---
title: "How to Find the Length of a List in Python"
date: 2020-02-17
status: publish
permalink: /python-length-of-a-list
author: "Brad Cypert"
excerpt: ""
type: blog
id: 2533
images:
  - woman-programming-on-a-notebook-1181359.jpg
category:
  - Python
tags:
  - Python
post_format: []
description: "Use len() to count a Python list, and see what changes when your data comes from a generator you can only walk once."
---

If you've got a Python list and want to know how many items are in it, call `len()`.

```python
numbers = [1, 2, 3, 4, 5]
print(len(numbers))  # 5
```

In CPython, the list already stores its size. `len()` reads that number, so a list with a million items takes the same amount of work to count as a list with five. [Python's `len()` docs](https://docs.python.org/3/library/functions.html#len) · [CPython's list implementation](https://github.com/python/cpython/blob/3.13/Objects/listobject.c)

## Counting a generator uses it up

Say I'm adding a failed-build count to a little command-line tool like the one I built for Jenkins. I'll use a short list of statuses here. A generator can yield the failures as we walk through the statuses, and `sum(1 for _ in failures)` counts each one. [My Jenkins CLI write-up](/building-a-jenkins-cli-with-python/)

```python
statuses = ["passed", "failed", "failed"]
failures = (status for status in statuses if status == "failed")

print(sum(1 for _ in failures))  # 2
print(list(failures))            # []
```

Calling `len(failures)` would raise a `TypeError` even before we started counting. The generator produces results as we ask for them. After `sum()` finishes, I can still use `statuses`, but that particular generator has given me everything it had. [Python's generator expression docs](https://docs.python.org/3/reference/expressions.html#generator-expressions)

## What if I need the items afterwards?

If my CLI is going to print the details too, I'd build the filtered list once. That gives me something I can count and loop over again.

```python
failures = [status for status in statuses if status == "failed"]
print(len(failures))  # 2
print(failures)      # ['failed', 'failed']
```

For a small report, I'd take the list. If I'm reading a stream of build results and the count is all I need, I'd count as I go and skip keeping a copy of every failure.
