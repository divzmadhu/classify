package main

import (
	_ "embed"
	"encoding/json"
	"fmt"
)

//go:embed models.json
var catalogJSON []byte

type modelEntry struct {
	ID           string
	Aliases      []string
	Availability string
	Service      string
}

var modelCatalog = func() map[string]modelEntry {
	var catalog struct {
		Default string
		Models  []modelEntry
	}
	if err := json.Unmarshal(catalogJSON, &catalog); err != nil {
		panic(err)
	}
	entries := make(map[string]modelEntry)
	for _, entry := range catalog.Models {
		for _, name := range append([]string{entry.ID}, entry.Aliases...) {
			if _, exists := entries[name]; exists {
				panic("duplicate model selector: " + name)
			}
			entries[name] = entry
		}
	}
	entries[""] = entries[catalog.Default]
	return entries
}()

func selectedModel(name string) (modelEntry, error) {
	entry, ok := modelCatalog[name]
	if !ok {
		return modelEntry{}, fmt.Errorf("unknown NATIVELANG_CLASSIFY_MODEL %q", name)
	}
	if entry.Availability == "private" {
		return modelEntry{}, fmt.Errorf("%s is private and has no SDK download", entry.ID)
	}
	return entry, nil
}
