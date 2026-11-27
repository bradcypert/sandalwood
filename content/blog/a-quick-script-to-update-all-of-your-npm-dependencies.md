---
title: "How to Update npm Dependencies and Read the Lockfile Diff"
date: 2018-03-21
status: publish
permalink: /a-quick-script-to-update-all-of-your-npm-dependencies
author: "Brad Cypert"
description: "Read npm outdated, update within your version range, and make a deliberate major upgrade while keeping package-lock.json reviewable."
type: blog
id: 280
category:
  - DevOps
  - javascript
tags:
  - javascript
  - npm
  - package.json
---

I used to delete my lockfile and pipe a list of outdated packages into `npm update`. I'd start with `npm outdated` today and look at what each package would actually update to. The lockfile gives me a before and after I can review.

## Read Current, Wanted, and Latest

Say a project has `"prettier": "^2.8.7"` in `devDependencies`, and its lockfile has `2.8.7`. `npm outdated` can show `2.8.7` under **Current**, `2.8.8` under **Wanted**, and a `3.x` version under **Latest**. Current is what I have installed. Wanted is the newest version my declared range allows. Latest is what the registry tags as `latest`. [The `npm outdated` docs](https://docs.npmjs.com/cli/v11/commands/npm-outdated/)


## Update within the range first

Here's what I'd run to take the patch update and see what moved.

```bash
npm update prettier
git diff -- package.json package-lock.json
npm test
```

With npm's default settings, I'd expect the range in `package.json` to stay at `^2.8.7` and the lockfile to show `2.8.8`. The diff also shows any transitive updates, which matters when a package brings along half the internet. [The `npm update` docs](https://docs.npmjs.com/cli/v11/commands/npm-update/)

## Make a major upgrade on purpose

If I want Prettier 3, I'll read its upgrade notes and install that major explicitly.

```bash
npm install --save-dev prettier@3
```

I check the manifest and lockfile again, then run the tests and formatter. A formatter upgrade can touch a lot of files, so I like to keep those changes easy to review. Once the updated lockfile is committed, CI can use `npm ci` to install from it for each run. [The `npm ci` docs](https://docs.npmjs.com/cli/v11/commands/npm-ci/)
