---
title: "JVM Resources"
description: "Java, Kotlin, Clojure, Scala, and Android — writing from years on the JVM."
date: 2020-01-10
lastmod: 2026-10-03
status: publish
permalink: /jvm-resources
author: "Brad Cypert"
excerpt: ""
type: page
id: 2260
layout: resource-notebook
resource:
  lead: >-
    Java got me onto the JVM, and somehow I kept winding up back there even when I got interested
    in other languages. I eventually got to ship something in a Lisp, which would've been news
    to me back in my high school Java class.
  featured:
    title: "The Builder Design Pattern"
    url: "/design-patterns-builder/"
    note: >-
      If adding one optional setting means writing yet another constructor, this is usually how
      I get myself out of it.
---

I've pulled together posts from the years I spent on the JVM. If you came here for one language, I've also got pages for [Java](/java-resources/), [Kotlin](/kotlin-resources/), [Clojure](/clojure-resources/), and [Scala](/scala-resources/).

<!--more-->

## More on JVM

{{< resource-topic title="Java" id="java" open=true >}}

[How to use Java’s Enums](/a-beginners-guide-to-java-enums/)
: I start with a compass, which is about as good an excuse as any to ask what Java can do with a handful of fixed choices.

[Reflection](/intro-to-reflection-in-java/)
: I had an idea for a web framework and one small problem. How would it know what to do with a class it had never seen before?

{{< /resource-topic >}}

{{< resource-topic title="Kotlin" id="kotlin" >}}

[Dependency Injection via The Facade Pattern](/the-facade-pattern-for-simple-dependency-injection/)
: I looked at Dagger and Koin and then looked at my little app again. The solution I ended up with was a lot smaller.

[Controllers in Ktor](/controllers-in-ktor/)
: My routes were all in the same place, which was lovely right up until I had to find one. Here's how I split them up.

[Testing via Expekt](/bdd-assertions-expekt-kotlin/)
: I just wanted a test for a dollar formatter that read like something I could say out loud.

[Kotlin Sequences](/sequence-a-kotlin-type/)
: How many lists did Kotlin just make for a few lines of code? That's why I wrote this one.

[Sealed Classes](/kotlin-sealed-classes/)
: What does a year need to know that a month doesn't? A calendar formatter turned out to be a good place to show why I like sealed classes.

[Testing Companion Objects](/static-methods-companion-objects-and-testing/)
: I was used to reaching for static methods in Java. Here's where I ended up when I wanted to test the same sort of code in Kotlin.

{{< /resource-topic >}}

{{< resource-topic title="Android" id="android" >}}

[SurfaceFlinger](/what-is-androids-surfaceflinger/)
: Your app draws one part of the screen. Who puts it together with the status bar and everything else?

[Testing views via FormatterObjects](/formatter-objects-testable-fragments/)
: The example is a New Year's Eve countdown. I wanted to test when it would show fireworks without trying to get the screen into that state.

[What Is ProGuard?](/what-the-heck-is-androids-proguard/)
: If an older Android project has a file full of ProGuard rules and you've wondered what it's doing there, here's the explanation I'd have wanted.

[Overriding Button Styles](/overriding-button-styles-in-android/)
: I thought Turnip's toggle button looked like it belonged in a flight simulator from 1998. I kept the button and changed how it looked.

[When to use a Dimensions file](/the-complete-guide-to-dimensions-in-android/)
: A grid in one of my apps needed its cells and headers to agree on their size, which is where this post started.

[Using ButterKnife with Kotlin](/using-butterknife-kotlin/)
: I liked the way ButterKnife looked in my code enough to put up with a few quirks when I switched over to Kotlin.

[Pending Intents](/android-pending-intents/)
: You tap a text notification and expect the right conversation to open. I wanted to know how to make that happen even if my app had stopped running.

[ListView/RecyclerView](/android-listview-recyclerview-adapters/)
: I pulled the list code out of my Turnip tutorial so I could spend a bit more time on what goes into each version.

{{< /resource-topic >}}

{{< resource-topic title="Clojure" id="clojure" >}}

[Futures in Clojure](/using-futures-in-clojure/)
: Sometimes there's work you can start now and an answer you won't need until later. This is how I think about futures.

[Intro to Async Programming](/clojure-async/)
: I stocked an imaginary warehouse with clothes so we'd have something to pass around while learning async. A banana makes an appearance, too.

[Guide to Clojure.Spec](/an-informal-guide-to-clojure-spec/)
: Ever look at a map in somebody else's code and wonder what on earth is supposed to be in it? That's where I'd start with spec.

[Provisioning a Clojure VM](/provisioning-a-development-environment-for-clojure-web-services-via-ansible-and-vagrant/)
: I wanted to be able to throw away a development environment and get it back without remembering everything I'd installed on it.

[Map vs PMap](/understanding-clojures-map-pmap/)
: So you tried the parallel version and your code got slower. Yeah, that's a thing.

[Linting with Kibit and Eastwood](/clojure-kibit-eastwood/)
: Two tools worth trying if you'd like a computer to catch some of the things you'd otherwise hear about in code review.

[The Thread Macro (->)](/threading-pipelines-in-clojure/)
: Jenny's user ID is 8675309 (of course it is). Let's make it a little easier to see how we get from that number to her first account.

[Multimethods](/mighty-morphing-multimethods/)
: How does a program know which Power Ranger gets the sword? An excellent excuse to talk about multimethods, if you ask me.

[JSON Web Tokens](/using-json-web-tokens-with-clojure/)
: You sign in and the app remembers you on the next request. What actually happened in between?

[Macros](/understanding-clojure-macros/)
: Macros took me a while to get my head around. I start the explanation by taking out the trash (bear with me).

[Postgres + YeSQL Trigram Search](/adding-trigram-searching-to-a-clojure-webapp/)
: I'd like search to find what I meant even if I can't quite remember how to spell it. Here's what that looked like in a Clojure app.

{{< /resource-topic >}}

{{< resource-topic title="Scala" id="scala" >}}

[Pagination with Slick](/pagination-in-scala-with-slick)
: When I wanted a page of results at a time, this was how I got the web app and the database to agree on which page we were on.

[Creating a Java Bean from a Scala class](/creating-a-java-bean-from-a-scala-class/)
: Sometimes a library hands you a perfectly reasonable request for a Java bean and all you've got is Scala. I've been there.

[Scheduling background tasks in Play](/scheduling-background-jobs-in-play-with-scala/)
: We needed Porios to keep up with new podcast information. Here's how I got the app to do that in the background.

[Upper/Lower Bounds in Scala](/upper-and-lower-bounds-in-scala/)
: Generics are handy until you need to get a little pickier about what somebody can put in them. Here's what I mean by pickier.

[Generics in Scala](/using-generics-in-scala/)
: I wrote a stack for eggs and then wanted one for bananas. The code I was about to copy and paste was a pretty good argument for generics.

{{< /resource-topic >}}
