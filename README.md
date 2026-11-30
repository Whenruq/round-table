# Round Table

On-chain arisan (rotating savings circles) on Gno.land — built for the
**Gnome Tavern Hackathon** (deadline 18 Dec 2026).

## What is an arisan?

An arisan is a rotating savings circle, a social-finance tradition across
Indonesia: a group of N people each contribute a fixed amount every round;
each round the whole pot goes to one member, rotating until everyone has
received it once. Round Table puts that circle on-chain: the realm holds
the pot in native GNOT, enforces who paid and whose turn it is, and renders
the circle's state on gnoweb.

## How it works

1. `CreateCircle(contribution)` — open a circle; creator is member #1.
2. `JoinCircle(id)` — members join until the circle is full.
3. `Contribute(id)` — every member pays the fixed contribution per round.
4. `PayoutRound(id)` — once all paid, the pot goes to this round's
   recipient and the round advances. After the last round the circle is
   complete.

## Status

- [x] Toolchain + dev wallet + deploy-path smoke test (30 Nov 2026)
- [ ] Realm implementation + tests (7–12 Dec)
- [ ] Deploy to Onyx testnet + full-cycle demo run (12 Dec)
- [ ] Demo video (14–15 Dec)
- [ ] DoraHacks submission (16–17 Dec)

## Deployed realm

_TBD — Onyx testnet (`onyx-1`), realm path `gno.land/r/<addr>/roundtable`._

## Development

```bash
gno fmt .
gno test .
gnodev .   # local chain + web UI
```
