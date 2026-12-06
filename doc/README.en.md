# Python API test

Deutsch: [README.de.md](README.de.md)

Python API test is a plugin for
[Neutrino](https://github.com/tuxbox-neutrino/neutrino), the software
that runs on many Linux set-top boxes. Neutrino lets Python scripts
show menus and windows, read settings, download files and more. These
calls are its Python API. The plugin makes most of them once and
writes down which answered and which failed, with the error. That
tells you whether the Python API works on a box: after you have built
the software for it, say, or before you write a plugin of your own.

## What you need

- A box whose Neutrino runs Python plugins. The images from the
  project's
  [build environment](https://github.com/tuxbox-neutrino/build-environment)
  do; an image is the complete software of a box. A Neutrino you build
  yourself needs the configure option `--enable-python`; without it
  the plugin is listed, and starting it does nothing.

## Install

### With the package manager

For a box whose image offers packages; the images from the build
environment named above do. The package is called `apitest`. The
images for the boxes do not contain it; you install it when you need
it.

On the TV, open the main menu and go to **Installation (service)** →
**Software Update** → **Package Management**. Choose `apitest` and
install it.

Or from a computer, over SSH, which gives you a command line on the
box. This command fetches the list of available packages
(`opkg update`) and then installs the package and the packages it
depends on (`opkg install`):

```bash
ssh root@<box-ip> "opkg update && opkg install apitest"
```

Type the commands of this page in a terminal on your computer. Every
`<…>` in them stands for a value of your own. Replace it as a whole,
together with its two angle brackets. `<box-ip>`, for example, is the
address of the box in your network: `ssh root@<box-ip>` becomes
`ssh root@192.168.1.20`. Neutrino shows the address in the main menu
under **System settings** → **Network**.

The commands are written for a shell such as bash, the usual one in a
Linux terminal. A `\` at the end of a line continues the command on the
next line. PowerShell and the command prompt of Windows do not know
that; we have not tried the commands there.

`root` is the administrator account of the box. The images from the
build environment set no password for it, so ssh asks for one only if
you have set one. The first time you connect, ssh asks whether you
trust the box; type `yes` and press Enter.

### By hand

For a box without packages. You need `git` and an SSH client with `scp`
on your computer; `<box-ip>` and the login as `root` are explained
under [With the package manager](#with-the-package-manager).

1. Fetch this repository on your computer:

   ```bash
   git clone https://github.com/tuxbox-neutrino/plugin-python-apitest.git
   cd plugin-python-apitest
   ```

2. Copy the plugin into a directory that Neutrino searches for plugins.
   The first part of the command creates the directory if it is
   missing, the second copies the files:

   ```bash
   ssh root@<box-ip> mkdir -p <plugin-dir> && \
       scp -r plugin/* root@<box-ip>:<plugin-dir>/
   ```

   `<plugin-dir>` is `/etc/neutrino/plugins` on the images from the
   build environment named above. A Neutrino built another way usually
   searches `/var/tuxbox/plugins`.

3. On the TV, open the main menu and choose **Installation (service)** →
   **Reload plugins**.

### Check

The main menu has the entry **Lua Plugins**. Its list holds the
plugins of every kind, and the plugin stands there as "API test".
With German menus the entry is called **Plugins**. If the plugin is
missing, open the main menu and choose **Installation (service)** →
**Reload plugins**.

## Use

The plugin sorts its calls into 16 areas. You can run them from the
menu of the box or from a computer. The texts of the plugin and of
the report are English.

### From the menu

Start the plugin from the list named under [Check](#check). It shows
a list with one entry for each area. Choose an entry to run that
area. When it has run, a box shows how many calls have answered so
far, the calls that failed, and where the report is.

Below the areas are two more entries:

- **run the ones that need nobody** runs the seven areas that show
  nothing and wait for no key, one after the other.
- **show the report** shows the box again, for everything run since
  the plugin was started.

### From a computer

`pyclient` is a program that comes with Neutrino. It runs a Python
script inside the running Neutrino and prints what the script hands
back. Started this way, the plugin shows no list. It runs the areas
you name and prints the report:

```bash
ssh root@<box-ip> pyclient \
    /usr/share/tuxbox/neutrino/plugins/apitest.py quiet
```

`quiet` stands for the seven areas that need nobody at the box; the
plugin also runs them when you name nothing. To run other areas, put
their names from the table below in place of `quiet`, with a space
between them, for example `hint hourglass window`. Given a name it
does not know, the plugin runs nothing and prints the names it knows.
If you installed the plugin by hand, the script is
`<plugin-dir>/apitest.py`.

### The areas

The first column is the name you give `pyclient`. The list on the box
shows the areas in the same order. Three of them have a longer name
there: `constants` is "the constants", `widgets` is "cwindow, ctext,
cpicture, header, signalbox" and `window` is "window, the box's own
drawing".

| Area | What it calls | On the screen |
|---|---|---|
| `constants` | the tables of constants, such as key codes, colours and paths | nothing |
| `misc` | version, text search, volume, mute | nothing |
| `configfile` | writes a settings file and reads it again | nothing |
| `filehelpers` | creates, copies, links and removes files | nothing |
| `curl` | encodes addresses, downloads from the box's own web server | nothing |
| `video` | Neutrino's mode, the id of a channel address, picture on | nothing |
| `threads` | starts a second thread and waits for it, one second | nothing |
| `menu` | a menu with an item of every kind | waits for a key |
| `hintbox` | a box with a hint, shown for one second | ends by itself |
| `messagebox` | a box with two buttons | waits for a key |
| `stringinput` | a text input | waits for a key |
| `hint` | a hint | ends by itself |
| `hourglass` | the hourglass, for one second | ends by itself |
| `cprogresswindow` | a progress window | ends by itself |
| `widgets` | a window with a text, a picture, a header and a signal box | ends by itself |
| `window` | drawing: boxes, lines, text, icons, a saved piece of screen | ends by itself |

`quiet` is the first seven. The three areas that wait for a key need
somebody at the remote control, also when you start them from a
computer.

The plugin leaves out the calls that would disturb the box or need
something to play: playing a file, showing a still picture, stopping
and restarting the running programme, sending Neutrino a message such
as standby, the software update and starting another script. The
cover flow and a few calls of the windows, texts, menus and threads
are not called either.

### The report

The report begins like this. It is from the PC build, a Neutrino built
for a desktop computer; a box names another Python version:

```text
Neutrino Python API test v1.0.0

API version 1.8
Python 3.13.5
91 of 91 calls answered

[constants]
  RC (77 entries)                ok   0, 1, 2
  SCREEN (6 entries)             ok   END_X, END_Y, OFF_X
  FONT (34 entries)              ok   BUTTON_TEXT, CHANNELLIST, CHANNELLIST_DESCR
```

Every line is one call: its name, `ok` or `FAIL`, and what the call
answered. After `FAIL` stands the error instead.

An area that cannot go on, because Neutrino does not hand out the
object its calls are tried on, say, gets a `FAIL` line "the area
stopped early". The areas after it still run.

`ok` means that the call came back without an error. It does not mean
that the answer is the one you expect, so read the answer as well. The
downloads show that: on a build whose web server does not listen on
port 80, such as the PC build, they come back with an error text and
still count as answered.

The report of the last run is the file `/tmp/apitest.log` on the box.

### What the plugin changes

Nothing that stays. It writes its test files into `/tmp/apitest` and
the report into `/tmp/apitest.log`. It sets the volume and the mute
state to the values they already have, and it downloads only from the
box's own web server.

## If something does not work

- **The plugin is not in the menu, or starting it does nothing.** Check
  [What you need](#what-you-need): the Neutrino on the box may have
  been built without Python.
- **The answer is "pyclient: not found".** The box has no `pyclient`:
  its Neutrino was built without Python; see
  [What you need](#what-you-need).
- **The answer names the script and says "not found".** The path of
  the script is wrong; see [From a computer](#from-a-computer).
- **A line of the report says `FAIL`.** Then that call does not work
  on your box. That is what the plugin is there to find.

Report a `FAIL`, or a problem with the plugin itself, as an *issue*, a
public report in the plugin's repository on GitHub: open
[github.com/tuxbox-neutrino/plugin-python-apitest/issues](https://github.com/tuxbox-neutrino/plugin-python-apitest/issues)
and click **New issue**. You need a free GitHub account for that; you
can create one at [github.com/signup](https://github.com/signup). Say
which box you use and the name and version of your image, and add the
report. Neutrino shows the name and version of the image in the main
menu under **Information** → **Image info**. This command copies the
report from the box to your computer:

```bash
scp root@<box-ip>:/tmp/apitest.log .
```

## For developers and packagers

| File | What it is |
|---|---|
| `plugin/apitest.py` | the plugin |
| `plugin/apitest.cfg` | the description Neutrino reads: name and type |
| `plugin/apitest/VERSION` | the version; it is kept only here |

An area is a function `test_<name>` in `plugin/apitest.py` with one
`check(...)` or `check_screen(...)` line for each call, and an entry
in the list `AREAS`. An area that shows nothing and waits for no key
is also in the list `QUIET`.

The Makefile installs the plugin into a directory tree, the way a
package build needs it:

```bash
make install DESTDIR=$PWD/dist
```

This puts the three files into
`dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX` and `PLUGIN_SUBDIR`
choose another path, and so does `PLUGIN_DIR`, which names the whole
directory.

`make check` lets `python3` read the plugin by the grammar of Python
3.10, the version on the boxes, and reports syntax errors. It does not
run the plugin, which works only inside Neutrino.

Every push to `master` that changes more than `.github/` raises the
last number in `plugin/apitest/VERSION`. The workflow "Plugin Version
Bump" does that with a commit of its own, so run `git pull` before you
push again. The workflow "Package Plugin" is started by hand; it sets
the tag for the version and keeps an archive of the sources with its
run.

The images build the package with the recipe `apitest_git.bb` in
[meta-neutrino](https://github.com/tuxbox-neutrino/meta-neutrino/tree/master/recipes-neutrino/neutrino-plugins-python).

## Authors and license

TangoCash wrote the plugin in November 2026, in the Neutrino source
tree of a compatible fork. On 23 November 2026, Sven Hoefer (vanhofen)
moved it into that fork's plugin collection and changed it there. The
Tuxbox project added the call with arguments from `pyclient` and the
version number.

The plugin was taken over from that plugin collection; the commits
name their source in their messages (`Origin commit data`). The
history of this repository begins with the move into the collection.
The commits before it are in the Neutrino tree of the fork.

Neither TangoCash nor vanhofen put a copyright line into the file. We
added one for each of them, with the author and the year from the
commits, above the line for the part the Tuxbox project added:

```
Copyright (C) 2026 TangoCash
Copyright (C) 2026 Sven Hoefer (vanhofen)
Copyright (C) 2026 Tuxbox-Project (call with arguments, version)
```

This repository distributes the plugin under the GNU General Public
License, version 2 or, at your option, any later version
(GPL-2.0-or-later), see `LICENSE`. This is how we arrive at that
license:

- The head of `plugin/apitest.py` has carried this notice since the
  first version of 2 November 2026, and it reads the same, word for
  word, today:

  ```
  This program is free software; you can redistribute it and/or
  modify it under the terms of the GNU General Public License
  as published by the Free Software Foundation; either version 2
  of the License, or (at your option) any later version.
  ```

- TangoCash put it there, and every later change was made to a file
  that carried it, so we take all of them to be under it.
- The fork's Neutrino tree, where the plugin began, and its plugin
  collection each have a file `COPYING` at their top level with the
  GNU General Public License, version 2. Those files, like our
  `LICENSE`, hold the text of version 2. That text lets a program's
  own notice add "or any later version"; the notice in
  `plugin/apitest.py` does, so we follow it.
- The part the Tuxbox project added is under the same license.

This is our reading of the file and its history, not a statement by
the authors. If you are one of the authors and want your copyright
line changed or removed, or see the license differently, please open
an issue.
