// Package roundtable implements "Round Table": an on-chain arisan
// (rotating savings circle) realm for the Gnome Tavern Hackathon.
//
// Arisan mechanics:
//   - A circle has N members and a fixed contribution per round.
//   - Each round, every member pays the contribution into the realm.
//   - When all members have paid, the whole pot goes to one member.
//   - The recipient rotates until every member has received the pot once,
//     then the circle completes.
//
// State machine (per circle):
//   Open      -> members can join until the circle is full
//   Active    -> rounds run: Collecting -> Payout -> next round
//   Completed -> every member has received the pot exactly once
//
// Heavy build window: 7-12 Dec 2026. This file is the setup-phase skeleton:
// types and state are declared, function bodies are stubs to be filled in.
package roundtable

// Circle is one arisan group.
type Circle struct {
	ID           int
	Creator      address
	Contribution int64 // per-member contribution per round, in ugnot
	Members      []address
	// PaidThisRound tracks which members already paid in the current round.
	PaidThisRound map[address]bool
	Round         int // current round, 0-based; recipient = Members[Round]
	Pot           int64
	Completed     bool
}

// Global realm state.
var (
	circles []*Circle
	nextID  int
)

// CreateCircle opens a new arisan circle. The creator is the first member.
// TODO(7-12 Dec): validate contribution > 0, member count bounds.
func CreateCircle(cur realm, contribution int64) int {
	panic("not implemented yet")
}

// JoinCircle adds the caller to an open circle.
// TODO: reject duplicates, reject full/completed circles.
func JoinCircle(cur realm, circleID int) {
	panic("not implemented yet")
}

// Contribute pays the caller's round contribution into the pot.
// The sent coins are checked against Circle.Contribution.
// TODO: verify sent amount via banker, mark PaidThisRound, update Pot.
func Contribute(cur realm, circleID int) {
	panic("not implemented yet")
}

// PayoutRound sends the pot to this round's recipient once everyone paid,
// then advances the round (or completes the circle after the last round).
// TODO: require all members paid; transfer pot; reset PaidThisRound.
func PayoutRound(cur realm, circleID int) {
	panic("not implemented yet")
}

// Render returns the markdown page gnoweb shows for this realm.
// TODO: list circles, members, who paid, whose turn, round history.
func Render(path string) string {
	return "# Round Table\n\nOn-chain arisan (rotating savings circles). Setup skeleton - full implementation lands 7-12 Dec 2026."
}
