---
title: "Rust Resources"
description: "Memory safety without a GC. Notes on traits, Drop, From/Into, and a few side projects."
date: 2024-03-20
lastmod: 2026-10-03
status: publish
permalink: /rust-resources
author: "Brad Cypert"
excerpt: ""
type: page
layout: resource-notebook
resource:
  lead: >-
    I tend to learn a language by finding an excuse to build something in it. With Rust, one of
    those excuses was that counting votes at our chili cookoff was getting old.
  featured:
    title: "Chili cookoff with Rust, Rocket, Render, and Supabase"
    url: "/chili-cookoff-with-rust-rocket-render-and-supabase/"
    note: >-
      We were counting chili votes out of a hat. I was learning Rust, and apparently that was
      all the excuse I needed to write a web server.
    label: "Featured project"
---

I was also learning a bit of machine learning and wanted to see if a program could tell country Taylor Swift from pop Taylor Swift. I had to write a fair amount of Rust to find out, which was most of the point.

<!--more-->

## More on Rust

{{< resource-topic title="Language" id="language" open=true >}}

[Rust's Drop trait](/rust-drop-trait/)
: Rust does some cleaning up when a value goes away. I wanted to know what happens if I need it to clean up something of mine, too.

[From and Into](/rust-from-into/)
: I kept seeing two different names for turning one type into another, so I sat down to work out how they fit together.

[Boxing things in Rust](/boxing-things-in-rust/)
: Putting something in a box sounds pretty straightforward. Here's why I might do it in Rust.

{{< /resource-topic >}}

{{< resource-topic title="Projects" id="projects" >}}

[Naive Bayes Classifier in Rust trained on Taylor Swift lyrics](/naive-bayes-classifier-in-rust-with-taylor-swift/)
: Could a program tell whether a lyric sounded more like country Taylor Swift or pop Taylor Swift? I had to find out.

{{< /resource-topic >}}
