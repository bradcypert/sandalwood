---
title: "TypeScript's Partial and What a PATCH Request Can Change"
date: 2020-01-10
status: publish
permalink: /typescript-what-is-a-partial
author: "Brad Cypert"
excerpt: ""
type: blog
id: 2237
images:
  - black-and-white-blank-challenge-connect-262488.jpg
category:
  - TypeScript
tags:
  - typescript
description: "Use Partial and Pick for a profile update, and handle omitted fields, explicit nulls, and incoming JSON."
---

`Partial<T>` makes every top-level property of `T` optional. If I had a `User` and wanted to send just a new display name to an update function, a partial is a handy way to describe that smaller object. The next question I'd ask is which fields that particular update should be allowed to change. [TypeScript's utility types](https://www.typescriptlang.org/docs/handbook/utility-types.html#partialtype)

## Pick the fields the endpoint can change

Say I'm building a profile editor. It can change a display name or a bio. `Pick` selects those two fields, and then `Partial` lets the caller send either one.

```typescript
type User = {
  id: string;
  displayName: string;
  bio: string | null;
  role: "member" | "admin";
};

type ProfilePatch = Partial<Pick<User, "displayName" | "bio">>;
```

`Partial<User>` would include optional `id` and `role` fields as well. With `ProfilePatch`, the type describes what the profile editor can actually change. [TypeScript's `Pick` docs](https://www.typescriptlang.org/docs/handbook/utility-types.html#picktype-keys)

## Leaving the bio alone or clearing it

If the request omits `bio`, I want to keep whatever the user already wrote. If it sends `bio: null`, I want to clear it. That's why I'm checking for `undefined` explicitly here. Using `patch.bio ?? user.bio` would keep the old bio when someone tried to clear it.

```typescript
function applyProfilePatch(user: User, patch: ProfilePatch): User {
  return {
    ...user,
    displayName: patch.displayName === undefined ? user.displayName : patch.displayName,
    bio: patch.bio === undefined ? user.bio : patch.bio,
  };
}

const user: User = {
  id: "42",
  displayName: "Brad",
  bio: "I write about programming languages.",
  role: "member",
};

console.log(applyProfilePatch(user, { displayName: "Brad C." }).bio);
// I write about programming languages.

console.log(applyProfilePatch(user, { bio: null }).bio);
// null
```

The type helps while I'm writing the code. At the HTTP boundary, I'd validate that the JSON contains allowed keys and values before passing it to `applyProfilePatch`. I'd test a rename and a clear separately, since both are valid requests and they should do different things to the bio. [TypeScript on runtime behavior](https://www.typescriptlang.org/docs/handbook/2/basic-types.html#erased-types)
