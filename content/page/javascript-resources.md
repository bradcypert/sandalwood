---
title: "JavaScript Resources"
description: "The language(s) of the web. TypeScript as well as JavaScript library and framework articles can be found here, too!"
date: 2020-01-09
lastmod: 2026-10-03
status: publish
permalink: /javascript-resources
author: "Brad Cypert"
excerpt: ""
type: page
id: 2232
layout: resource-notebook
resource:
  lead: >-
    I've written my share of React, though some of the JavaScript I've had the most fun with is
    the stuff I've snuck onto this blog. I wanted more out of my code blocks, so naturally I
    spent some time writing code to show code.
  featured:
    title: "What is a Partial in TypeScript?"
    url: "/typescript-what-is-a-partial/"
    note: >-
      Say somebody edits their profile and skips the bio. Did they mean to clear it? That's the
      question this post works through.
---

I got into TypeScript when I got tired of guessing what was in an object at two in the morning. If you've ever put a log statement in just to see what an object actually looks like, you know the feeling.

<!--more-->

## More on JavaScript

{{< resource-topic title="Vanilla JavaScript" id="vanilla-javascript" open=true >}}

[How to use Generators](/javascript-generators/)
: I came to this from Clojure, where I'd gotten used to asking for the next value without having to work out the rest of them first.

{{< /resource-topic >}}

{{< resource-topic title="React" id="react" >}}

[Fetching data when a component mounts with hooks](/fetching-data-with-react-hooks/)
: You open a page and it needs to go get its data. This was one of the first things I wanted to know how to do with hooks.

[Preventing access to React Router Routes](/auth-guarding-react-router-routes/)
: Here's what I did when part of a React app needed to send you to sign in before it let you through.

[Autosaving Data via HTTP with React Hooks](/autosaving-with-react-hooks/)
: As soon as I'd written enough in a text field to be annoyed at losing it, I'd want it to save itself. Here's a little example.

[Setup React with TypeScript](/how-do-i-use-typescript-with-react/)
: This is the setup I used to get TypeScript into a React project. It comes from the Create React App days.

[Lifecycle Methods and Hooks](/understanding-react-lifecycle-methods/)
: I learned React with classes. This was my way of working out where the things I used to do there would go with hooks.

{{< /resource-topic >}}

{{< resource-topic title="TypeScript" id="typescript" >}}

[Tuples in TypeScript](/typescript-tuples/)
: Here's what I mean when I say the order of the things in an array actually matters.

{{< /resource-topic >}}

{{< resource-topic title="Web Components" id="web-components" >}}

[Adding Web Components to a Hugo Blog](/adding-webcomponents-to-a-hugo-blog/)
: Can a static blog have a code block that does a little more? I tried it on this one.

{{< /resource-topic >}}

{{< resource-topic title="Tooling" id="tooling" >}}

[Update npm dependencies](/a-quick-script-to-update-all-of-your-npm-dependencies/)
: I like to be able to tell which upgrade caused a problem. This is how I keep a pile of npm updates small enough to review.

{{< /resource-topic >}}
