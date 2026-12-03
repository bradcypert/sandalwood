---
title: "Clojure Resources"
description: "Clojure — threading macros, multimethods, macros, async, spec, and a bit of web."
date: 2020-01-09
lastmod: 2026-10-03
status: publish
permalink: /clojure-resources
author: "Brad Cypert"
excerpt: ""
type: page
id: 2232
layout: resource-notebook
resource:
  lead: >-
    I came to Clojure by way of Python, which I'd taught myself because I was convinced you had
    to know it to work at a startup (I was naive). The first thing I fell for in Clojure was the
    REPL.
  featured:
    title: "Threading (not multi-threading)"
    url: "/threading-pipelines-in-clojure"
    note: >-
      Jenny's user ID is 8675309 (of course it is). Let's make it a little easier to see how we
      get from that number to her first account.
---

I could try a function while I was still writing the thing that called it. The longer I did that, the more I liked seeing how much I could build with maps and a handful of functions.

<!--more-->

## More on Clojure

{{< resource-topic title="Core Clojure" id="core-clojure" open=true >}}

[Multimethods](/mighty-morphing-multimethods)
: How does a program know which Power Ranger gets the sword? An excellent excuse to talk about multimethods, if you ask me.

[Macros](/understanding-clojure-macros)
: Macros took me a while to get my head around. I start the explanation by taking out the trash (bear with me).

{{< /resource-topic >}}

{{< resource-topic title="Async" id="async" >}}

[In-Depth Introduction to Async in Clojure](/clojure-async)
: I stocked an imaginary warehouse with clothes so we'd have something to pass around while learning async. A banana makes an appearance, too.

[Working with Futures](/using-futures-in-clojure)
: Sometimes there's work you can start now and an answer you won't need until later. This is how I think about futures.

[Map vs PMap](/understanding-clojures-map-pmap)
: So you tried the parallel version and your code got slower. Yeah, that's a thing.

{{< /resource-topic >}}

{{< resource-topic title="Spec" id="spec" >}}

[An Informal Guide to working with Clojure.spec](/an-informal-guide-to-clojure-spec)
: Ever look at a map in somebody else's code and wonder what on earth is supposed to be in it? That's where I'd start with spec.

{{< /resource-topic >}}

{{< resource-topic title="Development setup" id="tooling" >}}

[Setup Clojure Dev environment using Ansible + Vagrant](/provisioning-a-development-environment-for-clojure-web-services-via-ansible-and-vagrant)
: I wanted to be able to throw away a development environment and get it back without remembering everything I'd installed on it.

{{< /resource-topic >}}

{{< resource-topic title="Authentication" id="web" >}}

[JSON Web Tokens](/using-json-web-tokens-with-clojure)
: You sign in and the app remembers you on the next request. What actually happened in between?

{{< /resource-topic >}}
