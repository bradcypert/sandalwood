---
title: "List Processes by Memory Usage in Linux"
date: 2019-05-09
status: publish
permalink: /list-processes-by-memory-usage-in-linux
author: "Brad Cypert"
excerpt: ""
type: blog
id: 1367
images:
  - circuit-board-circuits-components-825258.jpg
category:
  - "Developer Tools"
tags:
  - linux
  - ps
  - terminal
description: "Sort Linux processes by resident memory with ps, then use PSS to tell how much of that memory is shared."
---

To see which Linux processes have the most memory resident in RAM, sort by `RSS`. Here's the command I'd start with on a system using procps.

```bash
ps -eo pid,rss,comm --sort=-rss | head -n 11
```

That gives me a header and up to ten processes. `-e` selects all processes, `-o` picks the columns, and the minus in `--sort=-rss` puts the largest values first. The `RSS` column is in KiB. [The `ps` manual](https://www.man7.org/linux/man-pages/man1/ps.1.html)

## What that 3 GB number actually meant

When I first wrote this, I had a systemd service crashing with an out-of-memory error. Hyper, the terminal app, showed up near the top of my list with about 3 GB. I called that memory usage in the original post. The column I'd sorted was `VSZ`, which measures virtual address space. That number includes mappings and reservations that may have little or nothing resident in RAM. `RSS` is a better starting point for the question I was asking. [The `ps` manual on output columns](https://www.man7.org/linux/man-pages/man1/ps.1.html#STANDARD_FORMAT_SPECIFIERS)

## How much of that memory is shared?

`RSS` counts a resident page in every process that maps it. If two processes share a 100 MiB mapping and all its pages are resident, that mapping adds 100 MiB to each process's RSS. PSS, or proportional set size, gives each process its share. In that example, the mapping contributes 50 MiB to each process's PSS. [The Linux kernel's memory accounting docs](https://docs.kernel.org/filesystems/proc.html)

Once I've picked a process from the list, I can compare both numbers. Replace `1234` with its PID. You need permission to inspect that process.

```bash
pid=1234
grep -E '^(Rss|Pss):' "/proc/$pid/smaps_rollup"
```

If I'm looking back at a service crash, I'd check the logs for the kill and the unit's memory limit too. The `ps` list is a snapshot of the processes running right now, and a service can hit its own `MemoryMax` limit even while the host still has RAM available. [systemd's resource controls](https://www.freedesktop.org/software/systemd/man/latest/systemd.resource-control.html#MemoryMax=)
