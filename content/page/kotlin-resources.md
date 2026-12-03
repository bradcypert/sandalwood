---
title: "Kotlin Resources"
description: "What I missed about Kotlin after going back to Java, plus my posts on testing, Ktor, and Android."
date: 2020-01-09
lastmod: 2026-10-03
status: publish
permalink: /kotlin-resources
author: "Brad Cypert"
excerpt: ""
type: page
id: 2232
layout: resource-notebook
resource:
  lead: >-
    I spent a few years using Kotlin for Android and for servers. When I went back to Java,
    I kept running into little spots where I wanted to write Kotlin again.
  featured:
    title: Sealed Classes
    url: /kotlin-sealed-classes/
    note: >-
      What does a year need to know that a month doesn't? A calendar formatter turned out to be
      a good place to show why I like sealed classes.
---

I'd gotten a little spoiled by sealed classes. I could add a case and let the compiler point me to the `when` expressions that needed updating. I missed sequences too, especially when I was just filtering a list and mapping over the results. It felt silly to make a list just to turn around and make another one.

<!--more-->

## More on Kotlin

{{< resource-topic title="Core Kotlin" id="core-kotlin" open=true >}}

[Kotlin Sequences](/sequence-a-kotlin-type/)
: How many lists did Kotlin just make for a few lines of code? That's why I wrote this one.

{{< /resource-topic >}}

{{< resource-topic title="Testing" id="testing" >}}

[BDD Assertions with Expekt](/bdd-assertions-expekt-kotlin/)
: I just wanted a test for a dollar formatter that read like something I could say out loud.

[Static Methods, Companion Objects, and Testing](/static-methods-companion-objects-and-testing/)
: I was used to reaching for static methods in Java. Here's where I ended up when I wanted to test the same sort of code in Kotlin.

{{< /resource-topic >}}

{{< resource-topic title="Ktor" id="web" >}}

I wrote both of these while building the same API. I got the routes out of one big file and immediately had a new question. How was I going to get the data to them?

[Controllers in Ktor](/controllers-in-ktor/)
: My routes were all in the same place, which was lovely right up until I had to find one. Here's how I split them up.

[The Facade Pattern for Simple Dependency Injection](/the-facade-pattern-for-simple-dependency-injection/)
: I looked at Dagger and Koin and then looked at my little app again. The solution I ended up with was a lot smaller.

{{< /resource-topic >}}

{{< resource-topic title="Android" id="android" >}}

A couple of these came from a little todo app I called Turnip. You'd be surprised how much Android there is to learn just to put some tasks on a screen.

[What Is Android's SurfaceFlinger?](/what-is-androids-surfaceflinger/)
: Your app draws one part of the screen. Who puts it together with the status bar and everything else?

[Formatter Objects for Testable Fragments](/formatter-objects-testable-fragments/)
: The example is a New Year's Eve countdown. I wanted to test when it would show fireworks without trying to get the screen into that state.

[Overriding Button Styles](/overriding-button-styles-in-android/)
: I thought Turnip's toggle button looked like it belonged in a flight simulator from 1998. I kept the button and changed how it looked.

[When to Use a Dimensions File](/the-complete-guide-to-dimensions-in-android/)
: A grid in one of my apps needed its cells and headers to agree on their size, which is where this post started.

[Pending Intents](/android-pending-intents/)
: You tap a text notification and expect the right conversation to open. I wanted to know how to make that happen even if my app had stopped running.

[ListView, RecyclerView, and Adapters](/android-listview-recyclerview-adapters/)
: I pulled the list code out of my Turnip tutorial so I could spend a bit more time on what goes into each version.

### Older Android tooling

[What Is ProGuard?](/what-the-heck-is-androids-proguard/)
: If an older Android project has a file full of ProGuard rules and you've wondered what it's doing there, here's the explanation I'd have wanted.

[Using ButterKnife with Kotlin](/using-butterknife-kotlin/)
: I liked the way ButterKnife looked in my code enough to put up with a few quirks when I switched over to Kotlin.

{{< /resource-topic >}}
