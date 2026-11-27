---
title: "Adding to a PHP Array and Why the Keys Matter"
date: 2019-02-01
status: publish
permalink: /php-add-array
author: "Brad Cypert"
excerpt: ""
type: blog
id: 872
images:
  - blur-business-close-up-270557.jpg
category:
  - PHP
tags:
  - PHP
description: "How to append to a PHP array, why gaps in numeric keys can turn a JSON list into an object, and when to keep or reset those keys."
---

If you're just here to add something to the end of a PHP array, use `$array[] = $value`. Say we've got the numbers 1 through 4 and want to add a 5.

```php
$numbers = [1, 2, 3, 4];
$numbers[] = 5; // [1, 2, 3, 4, 5]
```

You can also use `array_push($numbers, 6, 7)` to add several values in one call. It changes the array and returns the new count, so `$numbers = array_push($numbers, 6, 7)` would replace your array with an integer. When I'm adding one thing, I reach for `[]`. [PHP's `array_push()` docs](https://www.php.net/manual/en/function.array-push.php)

## How a PHP array turns into a JSON object

In the little Lumen API I built, `GET /dev` returns a list of developers. Let's use a plain PHP array to see what happens if we remove someone from that list and add another developer before sending the response. [The Lumen API tutorial](/building-a-simple-api-in-php-using-lumen/)

```php
$devs = ['Ada', 'Grace', 'Linus'];
unset($devs[1]);
$devs[] = 'Guido';

echo json_encode($devs); // {"0":"Ada","2":"Linus","3":"Guido"}
```

See that `{`? PHP arrays are ordered maps, even when we use them as lists. `unset()` leaves a gap at key `1`, and appending gives Guido key `3`. The keys are now `0`, `2`, and `3`, so `json_encode()` gives us an object. Any JavaScript caller expecting to call `devs.map()` is in for a surprise. [PHP's array docs](https://www.php.net/manual/en/language.types.array.php) · [PHP's JSON encoding docs](https://www.php.net/manual/en/function.json-encode.php)

### How PHP picks the next key

What if we take out the last item? For a moment, the array looks like a perfectly ordinary two-item list. Then we append `'d'`.

```php
$items = ['a', 'b', 'c'];
unset($items[2]);
$items[] = 'd';

echo json_encode(array_keys($items)); // [0,1,3]
```

Zend, PHP's engine, keeps track of the next integer key in a field called `nNextFreeElement`. It was already `3` when we removed `'c'`, and `unset()` left it alone. [Zend source](https://github.com/php/php-src/blob/master/Zend/zend_hash.h)

Start with `['a', 'b', 'c']` again and remove `'c'` with `array_pop($items)`. The next append uses key `2`. We had the same two items before either append. Afterwards, the `unset()` example encodes as a JSON object and the `array_pop()` example encodes as a list.

If `/dev` promises a list, I'd use `array_values()` right before encoding the response. That gives us the same names in the same order with keys starting at zero again. [PHP's `array_values()` docs](https://www.php.net/manual/en/function.array-values.php)

```php
echo json_encode(array_values($devs)); // ["Ada","Linus","Guido"]
```

I'd write a test that filters out a middle entry and checks that the response body is a JSON array. A test where everybody makes it through the filter can pass with the bug still there.

## When the keys are the point

If I'm building a lookup by developer ID, those keys are part of the data. Say Guido's ID is `81`.

```php
$devsById = [17 => 'Ada', 42 => 'Linus'];
$devsById[81] = 'Guido';
```

Reindexing that array would throw away the IDs! If the caller needs a list and still cares about the IDs, I'd put an `id` field on each record and return a list of those records. That way the API can promise a list and the caller can still look up Guido by ID.
