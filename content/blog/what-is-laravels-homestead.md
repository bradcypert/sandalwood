---
title: "What Is Laravel Homestead? A Guide to an Old Homestead.yaml"
date: 2020-02-29
status: publish
permalink: /what-is-laravels-homestead
author: "Brad Cypert"
type: blog
id: 2923
images:
  - gray-house-with-fireplace-surrounded-by-grass-under-white-731082.jpg
category:
  - PHP
tags:
  - homestead
  - laravel
  - PHP
description: "Found Homestead.yaml in a Laravel project? See how its folder mappings, sites, and databases fit together and what to check first."
---

Laravel Homestead gave my PHP projects a predictable place to run. Vagrant starts and provisions a virtual machine, and Homestead supplies the environment inside it, including PHP, Nginx, and a database. I could edit files on my machine and run the app in the VM. Laravel now treats Homestead as a legacy package and points to Sail as a modern alternative. [Laravel's Homestead docs](https://laravel.com/framework/docs/homestead)

## Reading a Homestead.yaml

If I've just cloned an old Laravel project and found a `Homestead.yaml`, these are the fields I'd look for. Here's a small example.

```yaml
ip: "192.168.56.56"

folders:
  - map: ~/code/notes
    to: /home/vagrant/code/notes

sites:
  - map: notes.test
    to: /home/vagrant/code/notes/public

databases:
  - notes
```

- `folders` connects a directory on my machine to a directory inside the VM. I edit the files in `~/code/notes`, and the web server sees them under `/home/vagrant/code/notes`.
- `sites` tells Nginx which directory to serve for a hostname. The `to` path lives inside the VM. For Laravel, it usually ends in `public`.
- `databases` tells Homestead which databases to create when it provisions the VM. The app's `.env` still has to connect to the right database. [Homestead configuration reference](https://laravel.com/framework/docs/homestead#configuring-homestead)

## What I'd check when the old app won't load

I'd run `vagrant status` from the directory with the `Vagrantfile`, then check that `notes.test` resolves to the configured VM IP on my machine. A local hosts-file entry is one way to do that. If Nginx answers and the app still looks missing, I'd use `vagrant ssh` to check whether the site's `public` directory exists inside the VM. Those checks narrow it down to the VM, the hostname, or the folder mapping before I start changing PHP versions. [Vagrant's command reference](https://developer.hashicorp.com/vagrant/docs/cli) · [Laravel's site mapping docs](https://laravel.com/framework/docs/homestead#configuring-nginx-sites)

For a new Laravel project where I want an isolated stack, I'd start with Sail. If the job is to get an existing Homestead project running, I'd use its checked-in configuration to understand what the app expects first. [Laravel's Sail docs](https://laravel.com/docs/13.x/sail)
