package roundtable

import (
	"chain"
	"testing"
)

func realmAddr() address {
	return chain.PackageAddress("gno.land/r/g1vrn6zg8csr363wftr4tfhw7p36erzd4zpdm4j0/roundtable")
}

func filledCircle(cur realm, contribution int64, deadline int64) int {
	testing.SetRealm(testing.NewUserRealm(alice))
	id := CreateCircle(cross(cur), contribution, 3, deadline)
	testing.SetRealm(testing.NewUserRealm(bob))
	JoinCircle(cross(cur), id)
	testing.SetRealm(testing.NewUserRealm(carol))
	JoinCircle(cross(cur), id)
	return id
}

func TestOrderIsPermutation(cur realm, t *testing.T) {
	reset()
	id := filledCircle(cur, 100, 100)
	c := circles[id]
	if len(c.Queue) != 3 {
		t.Fatalf("queue length = %d, want 3", len(c.Queue))
	}
	seen := make(map[address]bool)
	for _, m := range c.Queue {
		if seen[m] {
			t.Fatalf("member %s appears twice in payout order", m)
		}
		seen[m] = true
	}
	for _, m := range []address{alice, bob, carol} {
		if !seen[m] {
			t.Fatalf("member %s missing from payout order", m)
		}
	}
}

func TestExpireRoundRemovesDefaulter(cur realm, t *testing.T) {
	reset()
	testing.SetHeight(1000)
	id := filledCircle(cur, 100, 10)
	c := circles[id]

	// Alice and Bob pay; Carol does not.
	for _, m := range []address{alice, bob} {
		testing.SetRealm(testing.NewUserRealm(m))
		pay(100)
		Contribute(cross(cur), id)
	}
	if c.Pot != 200 {
		t.Fatalf("pot = %d, want 200", c.Pot)
	}

	// Expiring before the deadline must panic.
	testing.SetRealm(testing.NewUserRealm(dave))
	mustPanic(t, "expire before deadline", func() {
		ExpireRound(cross(cur), id)
	})

	// Move past the deadline and expire. Fund the realm for refunds.
	testing.SetHeight(1000 + 11)
	testing.IssueCoins(realmAddr(), chain.NewCoins(chain.NewCoin("ugnot", 200)))
	ExpireRound(cross(cur), id)

	if c.Pot != 0 {
		t.Fatalf("pot after expiry = %d, want 0 (refunded)", c.Pot)
	}
	if !c.Removed[carol] {
		t.Fatalf("carol should be removed as defaulter")
	}
	if len(c.Members) != 2 {
		t.Fatalf("members after expiry = %d, want 2", len(c.Members))
	}
	for _, m := range c.Queue {
		if m == carol {
			t.Fatalf("carol should not be in the payout queue")
		}
	}
	if c.Cancelled {
		t.Fatalf("circle should continue with 2 members, not cancel")
	}

	// The remaining two members can finish a full cycle.
	for round := 0; round < 2; round++ {
		for _, m := range []address{alice, bob} {
			testing.SetRealm(testing.NewUserRealm(m))
			pay(100)
			Contribute(cross(cur), id)
		}
		testing.IssueCoins(realmAddr(), chain.NewCoins(chain.NewCoin("ugnot", 200)))
		testing.SetRealm(testing.NewUserRealm(alice))
		PayoutRound(cross(cur), id)
	}
	if !c.Completed {
		t.Fatalf("circle should complete after the 2-member cycle")
	}
}

func TestCancelRefundsPot(cur realm, t *testing.T) {
	reset()
	id := filledCircle(cur, 100, 100)
	c := circles[id]

	testing.SetRealm(testing.NewUserRealm(alice))
	pay(100)
	Contribute(cross(cur), id)

	// Non-creator cannot cancel.
	testing.SetRealm(testing.NewUserRealm(bob))
	mustPanic(t, "non-creator cancel", func() {
		CancelCircle(cross(cur), id)
	})

	testing.IssueCoins(realmAddr(), chain.NewCoins(chain.NewCoin("ugnot", 100)))
	testing.SetRealm(testing.NewUserRealm(alice))
	CancelCircle(cross(cur), id)
	if !c.Cancelled {
		t.Fatalf("circle should be cancelled")
	}
	if c.Pot != 0 {
		t.Fatalf("pot after cancel = %d, want 0 (refunded)", c.Pot)
	}
}

func TestContributionCapPanics(cur realm, t *testing.T) {
	reset()
	testing.SetRealm(testing.NewUserRealm(alice))
	mustPanic(t, "contribution above cap", func() {
		CreateCircle(cross(cur), 1_000_000_000_001, 3, 100)
	})
	mustPanic(t, "deadline below minimum", func() {
		CreateCircle(cross(cur), 100, 3, 5)
	})
}
