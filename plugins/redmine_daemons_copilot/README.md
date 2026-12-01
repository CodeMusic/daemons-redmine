# redmine_daemons_copilot (T-662, DRAFT)

**THE COPILOT.** On every page of a project, *Talk with a daemon* opens a pane at the right: choose one of the team's
daemons (each user's **Daemon** field) or any daemon by its number, see its sprite, and talk with it about the ticket
or the project the page is on. Your earlier talks about the same page are listed to carry on. The pane stays open from
page to page until it is closed.

**The talks are EUDAIMONIA's**, not this plugin's: `POST /api/copilot/say` and `GET /api/copilot/talks` in
[daemons-eudaimonia](https://github.com/CodeMusic/daemons-eudaimonia) (`src/copilot.ts`) keep each person's talks
privately and ask the companion's hub to think as the daemon, in its own persona, with the talk's last turns. This
plugin sends the reader's own Redmine key, which EUDAIMONIA checks with Redmine; it keeps no table and no state.

- Turn on **The copilot** module in a project and give a role **Talk with daemons** (an admin has it already).
- Administration > Plugins > the copilot: **EUDAIMONIA's address** (`http://host.docker.internal:4741` from Redmine's
  container on roverbyteseer).
- Sprites and the daemons' names come from **redmine_daemons_people** (T-671) when it is installed with its `data/`.
- A ticket that carries a *Ticket* id (T-, C-, E-, B-) is read from PRAXIS; any other ticket is sent with its own words.
