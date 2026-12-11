# Example: version diff output

What the version-diff step returns, run on two small sample containers (no real tags). The tool itself is internal; this shows the shape of its output.

## GTM version diff

- Old: container version `41` (Live)
- New: container version `42` (Add sign_up + fix purchase)

## Tags: +1 / -0 / ~2

- ➕ **Vendor pixel** (`html`) — fires on: NO TRIGGER
    - ⚠️ HIGH: Custom HTML tag (arbitrary code)
- ✏️ **GA4 - Config** (`googtag`) — changed: parameter
    - ⚠️ MED: analytics config tag changed (check measurement ID)
    - `tagId`: `G-AAA111` → `G-BBB222`
- ✏️ **GA4 - Event - purchase** (`gaawe`) — changed: firingTriggerId
    - firingTriggerId: ['Order Confirmation'] → ['All Pages']
    - ⚠️ HIGH: now fires on every page (unfiltered pageview trigger)

## Triggers: +0 / -1 / ~0

- ➖ **Order Confirmation** (`PAGEVIEW`)

## Variables: +0 / -0 / ~1

- ✏️ **DLV - value** (`v`) — changed: parameter
    - `name`: `value` → `ecommerce.value`

## Needs attention

- tag 'Vendor pixel': HIGH: Custom HTML tag (arbitrary code)
- tag 'Vendor pixel': HIGH: no firing trigger
- tag 'GA4 - Event - purchase': HIGH: now fires on every page (unfiltered pageview trigger)
- trigger 'Order Confirmation' removed: confirm no tag depended on it
