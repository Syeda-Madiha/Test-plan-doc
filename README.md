# Test-plan-doc — central planning-docs store

Implementation plans for every ticket, stored **per ticket** and decoupled from the code repos.

## Layout
```
plans/<PROJECT>/<TICKET>/<surface>.md
  e.g. plans/JARKSA/JARKSA-4592/backend.md
                                 mobile.md
                                 web.md
                                 qa.md
```
- `<PROJECT>` = ticket prefix (JARKSA, JAR, …)
- `<surface>` = backend | mobile | web | qa

## How files get here
The Jarvis planning skills push automatically when a plan is finalized — see `scripts/store-plan.sh`.
Re-planning overwrites the same file; **git history is the version trail**.

## Retrieve a plan
`raw.githubusercontent.com/Syeda-Madiha/Test-plan-doc/main/plans/JARKSA/JARKSA-4592/mobile.md`
