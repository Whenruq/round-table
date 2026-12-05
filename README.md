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

## Rules the realm enforces

- The pot always equals the fixed contribution times the number of members.
- Every member receives the pot exactly once per circle.
- Payout only happens after every member has paid that round.
- Only members can contribute; double payment in a round is rejected, and
  the sent amount must match the contribution exactly.
- State is updated before any coins leave the realm.

## v2 hardening (weakness review, 5 Dec 2026)

A review of v1 found weaknesses; v2 fixes them:

- **Creator always got the first pot** (payout order was join order).
  v2 shuffles the payout order when the circle fills, seeded by SHA-256
  over the block height, circle ID and member list. Anyone can verify
  the order; nobody can predict it before the circle fills.
- **One non-payer could stall the circle forever**, locking everyone's
  money. v2 gives every round a deadline in blocks; after it passes,
  anyone can call `ExpireRound` to refund payers and remove defaulters.
- **No way to abort.** v2 adds `CancelCircle` (creator only, refunds the
  current pot).
- **Overflow risk** from unbounded contributions. v2 caps the
  contribution at 1e12 ugnot.
- **Raw ugnot numbers** were hard to read. v2 renders amounts in GNOT,
  lists who still needs to pay, shows the payout order and the deadline,
  and emits events for indexers.

Honest limits:

- A member who already received the pot and then defaults cannot be
  clawed back; expiry protects future rounds only. This is the same risk
  as a real-world arisan.
- Gno.land account signatures use Ed25519, which is not post-quantum.
  v2's ordering relies on SHA-256 (preimage resistance stays around
  128-bit against Grover's algorithm), but signature-level post-quantum
  security is a chain property no realm can change today.

## Status

- [x] Toolchain + dev wallet + deploy-path smoke test (30 Nov 2026)
- [x] Realm implementation + tests (5 Dec 2026, all tests green: full cycle,
  double contribution, early payout, non-member, wrong amount, join rules)
- [x] Deploy to Onyx testnet + full-cycle demo run (5 Dec 2026)
- [ ] Demo video (14–15 Dec)
- [ ] DoraHacks submission (16–17 Dec)

## Deployed realm

Onyx testnet (`onyx-1`):

- v1: `gno.land/r/g1vrn6zg8csr363wftr4tfhw7p36erzd4zpdm4j0/roundtable`
  (deploy tx `WITGnk8t0y04pZINw8uSUTfXumrkhHztSAvy/+7ySM4=`, height 1644916)
- v2 (hardened, current): `gno.land/r/g1vrn6zg8csr363wftr4tfhw7p36erzd4zpdm4j0/roundtablev2`
  (deploy tx `wUo3vZ4/e7RzDLTsWWYD5uioG/8xx+/9ejRlOcuQYww=`, height 1645135)

Gno realms are immutable, so v2 lives at its own path. Both versions
completed a full 3-member cycle on-chain on 5 Dec 2026 (create, 2 joins,
9 contributions, 3 payouts; final state: circle Completed, every member
received the pot once). In v2 the shuffled payout order put the creator
last, as intended.

## Development

```bash
gno fmt .
gno test .
gnodev .   # local chain + web UI
```
