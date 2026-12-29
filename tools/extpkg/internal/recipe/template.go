package recipe

import (
	"errors"
	"fmt"
	"regexp"
	"strings"
)

type platformTemplate struct {
	system   string
	url, ref template
}

// Bind every platform-specific value once. Only {version} changes on set.
func bindPlatform(system string, cfg Config) (platformTemplate, error) {
	vars := cfg.Platforms[system]
	for name := range vars {
		if name == "version" || !identifier.MatchString(name) {
			return platformTemplate{}, fmt.Errorf("invalid platform variable %q", name)
		}
	}
	url, err := parseTemplate(cfg.URL, vars)
	if err != nil {
		return platformTemplate{}, fmt.Errorf("URL: %w", err)
	}
	ref, err := parseTemplate(cfg.Ref, vars)
	if err != nil {
		return platformTemplate{}, fmt.Errorf("ref: %w", err)
	}
	return platformTemplate{system: system, url: url, ref: ref}, nil
}

// A template holds literal segments separated by {version} placeholders.
// Platform values are inserted literally, even if they contain braces.
type template []string

func parseTemplate(text string, vars Variables) (template, error) {
	if text == "" {
		return nil, nil // omitted ref
	}
	var parts template
	var part strings.Builder
	for {
		literal, rest, found := strings.Cut(text, "{")
		if strings.Contains(literal, "}") {
			return nil, errors.New("unmatched } in template")
		}
		part.WriteString(literal)
		if !found {
			if len(parts) == 0 && part.Len() == 0 {
				return nil, errors.New("template expands to an empty value")
			}
			return append(parts, part.String()), nil
		}
		name, tail, closed := strings.Cut(rest, "}")
		if !closed || !identifier.MatchString(name) {
			return nil, errors.New("invalid template variable")
		}
		text = tail
		if name == "version" {
			parts = append(parts, part.String())
			part.Reset()
			continue
		}
		value, ok := vars[name]
		if !ok {
			return nil, fmt.Errorf("template variable %q has no value", name)
		}
		part.WriteString(value)
	}
}

var identifier = regexp.MustCompile(`^[a-zA-Z0-9_-]+$`)
