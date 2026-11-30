package main

import "testing"

func TestCanonicalIDsShareLegacyServiceState(t *testing.T) {
	for selector, alias := range map[string]string{
		"nativelang-classify-1.5b-q8_0-r3": "compact", "small": "compact", "": "compact",
		"nativelang-classify-4b-q4_k_m-r1": "standard", "nativelang-classify-0.6b-q8_0-r1": "tiny",
	} {
		a, err := modelService("/user", selector)
		if err != nil {
			t.Fatal(err)
		}
		b, err := modelService("/user", alias)
		if err != nil || a != b || a.daemonCommand() != b.daemonCommand() {
			t.Errorf("%s: %v vs %v", selector, a, b)
		}
	}
	for _, s := range []string{"large", "DM-CLASSIFY", "../other", "nativelang-classify-4b-q4_k_m-r2"} {
		if _, err := modelService("/user", s); err == nil {
			t.Errorf("unexpectedly accepted %q", s)
		}
	}
}
