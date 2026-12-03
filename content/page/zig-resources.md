---
title: "Zig Resources"
description: "Zig — interfaces, release modes, C interop, zig fetch, and a B+ tree."
date: 2025-09-10
lastmod: 2026-10-03
status: publish
permalink: /zig-resources
author: "Brad Cypert"
excerpt: ""
type: page
id: 2232
layout: resource-notebook
resource:
  lead: >-
    I like how much Zig makes me think about what the computer is doing. I also thought it'd be
    fun to build my own database, so I've given myself plenty of chances to think about it.
  featured:
    title: "Interfaces in Zig"
    url: "/interfaces-in-zig/"
    note: >-
      I kept running into interfaces in the Zig standard library and wanted to see how they
      worked. I started by looking at an allocator.
---

That database is [LowkeyDB](https://github.com/bradcypert/lowkeydb). One of my favorite things about a project like this is getting stuck on something I thought I understood. Once I've figured it out, writing it down usually helps me catch the bit I was still hand-waving.

<!--more-->

## More on Zig

{{< resource-topic title="Language internals" id="language-internals" open=true >}}

[Zig's release modes](/zigs-release-modes/)
: I think it's worth knowing what you're asking the compiler to do when you pick a release mode. This is my attempt to make the choice easier to remember.

[Multithreading in Zig](/multithreading-zig/)
: My tests were taking longer than I wanted. I tried running them together and got an excuse to learn a bit more about threads in Zig.

[Using C libraries in Zig](/using-c-libraries-in-zig/)
: I wanted to see how it felt to use a C library from Zig. The photo in the post came out a little more sepia than it went in.

[Add git dependencies with zig fetch](/adding-dependencies-to-your-zig-project-with-zig-fetch/)
: I had to read the Zig CLI's source to get this working. Hopefully the post can spare you the trouble.

{{< /resource-topic >}}

{{< resource-topic title="Systems projects" id="systems-projects" >}}

[Writing a B+ Tree in Zig](/writing-a-b-tree-in-zig/)
: At some point a database has to put the data somewhere and be able to find it again. Here's what I built for that part of LowkeyDB.

{{< /resource-topic >}}
