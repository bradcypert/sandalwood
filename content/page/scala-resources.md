---
title: "Scala Resources"
description: "Scala combines object-oriented and functional programming in one concise, high-level language. Most of these examples use Scala 2.X."
date: 2020-01-10
lastmod: 2026-10-03
status: publish
permalink: /scala-resources
author: "Brad Cypert"
excerpt: ""
type: page
id: 2260
layout: resource-notebook
resource:
  lead: >-
    I got into Scala because I could stay on the JVM and try writing programs a little
    differently than I did in Java. I was using Scala 2 for most of this, if that gives you an
    idea of how long ago some of these posts were written.
  featured:
    title: "Generics in Scala"
    url: "/using-generics-in-scala/"
    note: >-
      I wrote a stack for eggs and then wanted one for bananas. The code I was about to copy and
      paste was a pretty good argument for generics.
---

Some of these came out of working on Porios, where we wanted to keep up with new podcasts even when nobody had the site open. Some came out of me getting to a part of Scala I didn't understand and deciding to write an example until I did.

<!--more-->

## More on Scala

[Pagination with Slick](/pagination-in-scala-with-slick)
: When I wanted a page of results at a time, this was how I got the web app and the database to agree on which page we were on.

[Creating a Java Bean from a Scala class](/creating-a-java-bean-from-a-scala-class/)
: Sometimes a library hands you a perfectly reasonable request for a Java bean and all you've got is Scala. I've been there.

[Scheduling background tasks in Play](/scheduling-background-jobs-in-play-with-scala/)
: We needed Porios to keep up with new podcast information. Here's how I got the app to do that in the background.

[Upper/Lower Bounds in Scala](/upper-and-lower-bounds-in-scala/)
: Generics are handy until you need to get a little pickier about what somebody can put in them. Here's what I mean by pickier.
