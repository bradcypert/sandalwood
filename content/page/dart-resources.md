---
title: "Dart Resources"
description: "Dart is a client-optimized language for fast apps on any platform. Flutter, CI, and Bosun."
date: 2020-01-09
lastmod: 2026-10-03
status: publish
permalink: /dart-resources
author: "Brad Cypert"
excerpt: ""
type: page
id: 2232
layout: resource-notebook
resource:
  lead: >-
    I've written plenty about Flutter, and I still think it's a lot of fun. I also got
    interested enough in what Dart could do on the command line to go and write a library for
    it.
  featured:
    title: "Futures and Streams"
    url: "/dart-futures-and-streams"
    note: >-
      If you're waiting for some Dart code to get back to you, here's how I decide which one to
      reach for.
---

I built [Bosun](https://github.com/bradcypert/bosun) because I could find plenty of advice on how to put a web app together and very little on how to put a CLI together. A command-line tool gets complicated pretty quickly once you've given it more than a couple of things to do.

<!--more-->

## More on Dart

{{< resource-topic title="Core Dart" id="core-dart" open=true >}}

[Working with JSON](/working-with-json-in-dart)
: I used the list of repos from my GitHub account as an example of the sort of response a Dart app might have to make sense of.

[Constructors (and their many forms)](/the-many-constructors-of-dart)
: Dart gives you quite a few ways to make a new object. I had to sit down and work out why I'd use each one.

{{< /resource-topic >}}

{{< resource-topic title="CI/CD" id="cicd" >}}

[Run tests and publish with GitHub Actions](/dart-packages-with-github-actions)
: I tried this on a little frontend library I was writing in Dart. It was nice to let GitHub take care of publishing after the tests ran.

[Upload coverage to Codecov with GitHub Actions](/how-to-upload-coverage-to-codecov-for-dart)
: Here's how I got my Dart test coverage to show up where I could actually see it after a push.

{{< /resource-topic >}}

{{< resource-topic title="Flutter" id="flutter" >}}

[Routing inside the Scaffold](/flutter-routing-inside-of-the-scaffold)
: I wanted the drawer to stay put when I opened another screen. That's a small request until the whole layout gets swapped out.

[Querying Width, Height, and Device Orientation](/how-to-query-flutter-dimensions-with-mediaquery)
: Handy when you need to know how much room the app really has on the phone in front of you.

[Reusable SimpleDialog Bodies](/reusable-simpledialog-bodies-in-flutter)
: Eventually I wanted the same bit of UI in another dialog. Here's where I pulled it out so I could use it twice.

[WTF are Slivers](/wtf-are-slivers)
: If you've heard the word sliver and wondered what it has to do with scrolling, I had enough questions about it to write this.

{{< /resource-topic >}}

{{< resource-topic title="Bosun (CLIs in Dart)" id="bosun-clis-in-dart" >}}

[Building a CLI in Dart with Bosun](/building-a-cli-in-dart-with-bosun)
: We build the shape of a little tool for working with containers. The name is Containy (I know).

{{< /resource-topic >}}
