---
title: "Go Resources"
description: "Simple, boring, and excellent for servers, CLIs, and gRPC. The language I reach for when I want to ship."
date: 2024-11-08
lastmod: 2026-10-03
status: publish
permalink: /go-resources
author: "Brad Cypert"
excerpt: ""
type: page
layout: resource-notebook
resource:
  lead: >-
    Go is usually what I reach for when I need a server or a command-line tool and I'd like to
    have it done by Tuesday.
  featured:
    title: "How Golang Interfaces Work"
    url: "/how-golang-interfaces-work/"
    note: >-
      What makes a Reuben a sandwich? Believe it or not, this is how I explain Go interfaces.
---

When I was learning Go, I put off writing tests for my CLI for longer than I care to admit. Then I moved a little bit of code around and the tests were suddenly much easier to write. A lot of my favorite Go discoveries have been about that exciting.

<!--more-->

## More on Go

{{< resource-topic title="Language" id="language" open=true >}}

[Golang: What is a receiver function?](/go-receiver-function/)
: Say you tell a counter to go up and it stays right where it was. That's a handy way to see why the receiver matters.

[Go Channels](/go-channels/)
: Here's where I'd start if you've got two things running at once and need one to hand a result to the other.

[Go's WaitGroup](/go-waitgroup/)
: Starting several jobs is easy enough. How do you know when the last one is done?

[Log is dead, long live slog](/go-slog/)
: If you've ever tried to piece together what happened from a wall of log messages, here's what Go gives you to make that easier.

{{< /resource-topic >}}

{{< resource-topic title="Networking and tooling" id="networking-and-tooling" >}}

[gRPC fundamentals with Go](/grpc-fundamentals-with-go/)
: We order a coffee and see what it takes for two Go services to get it to us.

[Testing a Cobra CLI in Go](/testing-a-cobra-cli-in-go/)
: The example comes from Deckard, the CLI I was writing while I was still finding reasons to put off testing it.

[Using Mongo's ObjectIDs with Go-Graphql](/using-mongos-objectids-with-go-graphql/)
: This one started with a book in a database and an ID that was making my API more work than I'd expected.

[An Introduction to Targeting Web Assembly with Golang](/an-introduction-to-targeting-web-assembly-with-golang/)
: I wanted to see if I could get a bit of Go running in a browser. Here's the little example I ended up with.

[Building a Soil Moisture Sensor in TinyGo with Arduino](/building-a-soil-moisture-sensor-in-tinygo-with-arduino/)
: I wanted an Arduino to tell me when the soil was dry. Naturally, I tried writing the code in Go.

{{< /resource-topic >}}
