---
title: "Gleam Resources"
description: "A friendly language for building type-safe systems on the Erlang VM. I'm currently building an SMTP server in it."
date: 2026-06-11
lastmod: 2026-10-03
status: publish
permalink: /gleam-resources
author: "Brad Cypert"
excerpt: ""
type: page
layout: resource-notebook
resource:
  lead: >-
    I've been building an SMTP server in Gleam. Getting a mail server to say hello is a pretty
    good afternoon. Figuring out what it should say next is where I started learning things.
  featured:
    title: "Retro: Building an SMTP Server in Gleam - Part 1"
    url: "/retro-building-an-smtp-server-in-gleam/"
    note: >-
      My first stab at getting a mail server to talk to a client, and a few of the things I
      learned along the way.
    label: "Featured project"
    companion:
      title: "sheesh on GitHub"
      url: "https://github.com/bradcypert/sheesh"
      note: >-
        Poke around the code if you'd like to see what made it past the blog post.
---

I'm calling it [sheesh](https://github.com/bradcypert/sheesh). I'd spent plenty of time writing things that spoke HTTP, and I wanted to see what the conversation looked like when my code was the thing answering a mail client.

<!--more-->

## The TCP layer {#building-an-smtp-server}

I'm using Rawhat's [Glisten](https://github.com/rawhat/glisten) library to handle the connection. That left me with the part I was curious about in the first place, which was what to say back to the client.
