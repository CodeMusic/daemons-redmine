# redmine_daemons_tiiny (T-661, DRAFT)

**THE TIINY IN REDMINE.** Under each ticket's description, *Flesh this out* asks the house's model for a fuller
description, what would show it done and what is still to decide. It comes back as a DRAFT in a box. You change it as
you like, and *Add as my note* adds it as your note; nothing is written before that. Each project's **Ask the Tiiny**
answers a question from that project's tickets and names the tickets it read.

**The work is EUDAIMONIA's**, not this plugin's: `POST /api/tiiny/flesh` and `/api/tiiny/ask` in
[daemons-eudaimonia](https://github.com/CodeMusic/daemons-eudaimonia) (`src/tiiny.ts`), which reads the tickets from
PRAXIS and asks the house's LiteLLM (`seer-talk`). This plugin sends the reader's own Redmine key, which EUDAIMONIA
checks with Redmine; it keeps no table and no state, so it has nothing to carry across when Redmine is retired.

- Turn on the **The Tiiny** module in a project and give a role **Ask the Tiiny**.
- Administration > Plugins > the Tiiny: **EUDAIMONIA's address** (`http://host.docker.internal:4741` from Redmine's
  container on roverbyteseer).
- Ask the Tiiny works for the projects PRAXIS mirrors (DAEMONS, THE COMPANION, EUDAIMONIA, DAEMONS EMBODIED). Flesh
  this out works anywhere: a ticket that carries a *Ticket* id is read from PRAXIS, any other is sent with its own
  words and newest notes.
