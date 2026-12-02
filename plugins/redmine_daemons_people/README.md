# redmine_daemons_people -- PEOPLE (T-671, DRAFT)

A user of CodeMusic Daemons is a person or an AI agent, and its picture is a daemon or a picture of its own.

| | What it does |
|---|---|
| **Kind** | Making a user asks which it is: a **Person** or an **AI agent**. A user field, required, set by an admin: no one changes their own, on the form or through the API. |
| **A daemon as the picture** | On a user's form the Daemon field's list of names becomes pictures grouped by type, with a box to find one by name. |
| **A picture of your own** | Or a photo taken with the camera, or an image file. It is shown in place of the daemon and can be given back for the daemon at any time. |
| **Drawn everywhere** | Wherever Redmine draws a user's picture it draws this one. A user with neither keeps Redmine's initials. |

## What it leaves alone

The **Daemon** and **Daemon sprite** user fields stay as they are: EUDAIMONIA's dashboard reads and writes them, and
this plugin only reads Daemon. No address, API name or table of Redmine's changes. The plugin adds one table of its
own, `daemons_people_pictures`, and one user field, **Kind**.

## A picture of your own

- The browser makes it 256 by 256 before it is sent, so only a small picture leaves the device.
- The server keeps a PNG or a JPEG and nothing else, at most 300 KB and 1024 on a side, and leaves out everything
  that is not the picture: where and when a photo was taken (EXIF), comments, text, and anything after the
  picture's end. It does this by walking the file's own parts (`lib/daemons_people/image_clean.rb`); nothing is
  decoded and no image program runs.
- It is kept in the database, one a user, so the nightly dump carries it. It goes when its user is deleted.
- A person changes their own on **My account**; an admin changes anyone's on the user's form.
- It is sent only to someone Redmine already lets see that person (a member of a project they share, an admin,
  the person themself), signed in or with their key. Signed out, with no project public, nobody is sent one. A
  daemon's sprite is anyone's.
- The camera opens where the site is reached over https, or on a phone. Elsewhere there is **Choose a file**.

## The daemons

`data/` is made on the server and is not in this repository:

```sh
plugins/redmine_daemons_people/build.sh <daemons-companion checkout> <DAEMONS checkout>
```

It writes `data/daemons.json` and `data/sprites/<id>.png` from the companion's INDEX cards and DAEMONS' own front
sprites, the two places EUDAIMONIA's picker reads, so a daemon's id here is its id there. Run it again when the
daemons change; no restart is needed. Without `data/` the plugin still loads: the list of names stays, and pictures
of one's own still work.

## Kind, for the users already there

The migration gives every existing user a Kind so that nothing of theirs stops saving: a login beginning `lane-`
is an **AI agent**, everyone else a **Person**. An admin changes any of them on the user's form.

## Install, and take out

```sh
cp -R plugins/redmine_daemons_people <redmine>/plugins/
<redmine>/plugins/redmine_daemons_people/build.sh <daemons-companion> <DAEMONS>
bundle exec rake redmine:plugins:migrate NAME=redmine_daemons_people RAILS_ENV=production
# restart Redmine
```

To take it out: `bundle exec rake redmine:plugins:migrate NAME=redmine_daemons_people VERSION=0 RAILS_ENV=production`
(this removes the pictures of one's own and the Kind field), remove the folder, restart.

## Test

```sh
ruby plugins/redmine_daemons_people/test/image_clean_test.rb
```
