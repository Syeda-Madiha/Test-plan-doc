---
ticket: JARKSA-4592
title: App-Wide Forms & Filters UI Refresh
flow: Shared
codepush_eligible: true
critical_path: none
api_contract_source: "N/A — pure UI, no backend dependency"
created: 2026-06-29
---

# App-Wide Forms & Filters UI Refresh — implementation plan

## Overview
Restyle the **generic form & filter field system** across the Jarvis mobile app to the approved warm **"CL" FieldCard** design (ref: `Form Fields Redesign (standalone).html`). Every field type is restyled **in place** — no behavioural or data change — so the change propagates everywhere the central field renderers are used (Add/Edit forms, filters, bottom sheets) from one set of edits.

- **Flow:** Shared (the field system spans CRM, Pulse, LC, Flow).
- **CodePush:** JS-only → **eligible** (no native/`android/`/`ios`/native-dep changes).
- **Critical path:** none directly, but the field system is used inside `AddTask` and `PostAd`, so those get regression-tagged smoke coverage.
- **Key decisions:**
  - **Component owns the FieldCard, wrapper is layout-only.** Each field component renders its own bordered card (`CL.card` bg, `1px CL.hair` → `${accent}33` when filled, radius `CL_RADIUS.field`=14, padding 11×13); the `DynamicViewHelper` wrappers (`getBottomSheetView`, `renderCalender`) are reduced to spacing-only to kill the double-border. `getSelectionFieldView`'s shared `styles.inputView` is left intact (its component, `DeferSelectionField`, is borderless and relies on it).
  - **Accent is tenant-driven** — `TenantVariables.tenantVariables.primary`, never the mockup's demo teal `#0E8B8D`.
  - **Tokens live in `@/Containers/Screens/Clients/clientsTokens` (`CL`, `CL_RADIUS`)** — reused app-wide for the field system (matches `FormInputSimplified`), not duplicated.
- **Scope IN:** text/simplified input, drill-in select, chip group/selector, client/defer-selection field, date + date-range fields, the multi-select picker (full-screen + bottom-sheet), filled-field state, and the icon-tile treatment — all via the central renderers.
- **Scope OUT:** backend/data/Redux/Realm changes; the bottom tab bar; per-screen one-off forms that don't route through `DynamicViewHelper`.

## Context Snapshot
- **Design source of truth:** `Form Fields Redesign (standalone).html` (artboards: Filters, Add/Edit form, Multi-select picker, Multi-select bottom-sheet, After-selection filled state). Accent `#0E8B8D` is the demo tenant's only — real accent stays tenant-themed.
- **Central renderer:** `src/Helpers/DynamicViewHelper.js` → `getSimplifiedInputFieldView`, `getSelectionFieldView`, `getChipSelectorView`, `getBottomSheetView`, `renderCalender`, `getDateRangePickerView`.
- **Field components touched:**
  - `src/Components/common/FormInputSimplified.js` — text field (already on CL tokens; reference impl).
  - `src/Components/common/Chip.js` / `src/Components/common/ChipSelector.js` — chip group with checks.
  - `src/Components/SelectionBottomSheet.js` — the multi-select picker (search, selected-chips bar, list rows w/ check, footer).
  - `src/Components/common/BottomSheetSelector.js` — the selector field (FieldCard + icon tile + selected chips) that opens the picker.
  - `src/Components/common/SelectionListField.js` — generic image+chevron selection field (filter date fields, etc.).
  - `src/Components/common/DynamicDatePicker.js` — single date/time field.
  - `src/Components/DateRangePicker.js` — date-range filter field.
- **Tokens:** `src/Containers/Screens/Clients/clientsTokens.js` — `CL` (bg/card/ink/body/muted/faint/hair/hair2) + `CL_RADIUS` (field 14, tile 11, pill 999).
- **KB:** field system is undocumented in the KB (pure presentational); the repo + the approved design file are authoritative.

## Task Breakdown
1. **Tokens are in place** — confirm `CL` / `CL_RADIUS` exported from `clientsTokens.js`; no change. *Dep: none.*
2. **Text field** — `FormInputSimplified.js`: FieldCard border `CL.hair`→accent on focus/fill, 38×38 radius-11 accent icon tile, floating label, clear button. (Already done — verify only.) *Dep: T1.*
3. **Chip group** — `Chip.js` / `ChipSelector.js`: pill `h38` radius `999`, selected = `${accent}14` bg + accent border + check icon, unselected = card + hair. *Dep: T1.*
4. **Multi-select picker** — `SelectionBottomSheet.js`: header + "{N} selected" pill, search box (`h44` radius 12), selected-chips bar, list-header "{N} … / Select all", list rows with checkbox (22, radius 6, accent fill+white check when on) + selected tint `${accent}08`, footer Cancel/Apply. Preserve pagination/search/multi-heading/avatars. *Dep: T1.*
5. **Selector field** — `common/BottomSheetSelector.js`: FieldCard (border `CL.hair`→`${accent}33` when filled), 38×38 radius-11 icon tile (accent-on-fill), label + value/"{N} selected", chevron, accent-pill selected chips. *Dep: T1.*
6. **Generic selection field** — `common/SelectionListField.js`: convert round bordered icon to 38×38 radius-11 accent tile (accent14 → solid accent + white icon when filled), 18px glyph. *Dep: T1.*
7. **Date field** — `common/DynamicDatePicker.js`: FieldCard on `childContainerView` (CL.card, border `CL.hair`→`${accent}33` when a date is picked, radius 14, padding 11×13); icon tile already square accent. *Dep: T1.*
8. **Date-range field** — `DateRangePicker.js`: FieldCard (`dateView` → CL.card, `CL.hair`→accent33 when filled, radius 14); icon `imageContainer` → 38×38 radius-11 accent tile (accent-on-fill), 18px glyph. *Dep: T1.*
9. **Kill double borders in the renderers** — `DynamicViewHelper.js`: make `getBottomSheetView`'s wrapper and `renderCalender`'s wrapper **layout-only** (margins; drop border/bg/radius/padding) so the component-owned FieldCard is the single boundary. Leave `getSelectionFieldView`'s shared `styles.inputView` border intact (DeferSelectionField is borderless). *Dep: T4–T8.*
10. **testIDs + i18n** — add stable testIDs to the key field elements the Maestro flows target; add any new strings (none expected — labels are data-driven) to `src/Translations/resources/*`. *Dep: T2–T9.*

## Navigation & Entry Points
None. No new routes/params; the field system is rendered in existing screens/sheets.

## Data & Persistence Changes
None. No Redux/Realm/AsyncStorage change — values, slices, and form keys are untouched.

## Interface & Contract Changes
None — pure presentational. No `*RequestBuilder.js` change, no backend dependency.

## Tenant & Permission Gating
Unchanged. The redesign reads the existing per-tenant accent (`TenantVariables.tenantVariables.primary`) and does not add tenant/permission gates. RTL preserved everywhere (`GenericHelpers.isRtl()`, `rowReverse`, `directionStyle`).

## Test Plan (Maestro E2E)
```
.maestro/JARKSA-4592-addtask-form-fields.yaml
  Journey: launch (permissions allow) → login (agent) → Clients → Add Task →
           assert the restyled fields render and accept input
  Assertions: assertVisible "addtask-client-field"; type into name; assertVisible the
              filled-state floating label; assertVisible "addtask-submit"
  Tags: [smoke, regression, agent-only]      Preconditions: agent acct, ≥1 client

.maestro/JARKSA-4592-multiselect-picker.yaml
  Journey: open a multi-select field → assert search box + list rows + checkboxes →
           select 2 → assert "{2} selected" chip + Apply → assert filled chips on the field
  Assertions: assertVisible "ms-search"; assertVisible "ms-apply"; assertVisible selected chips
  Tags: [regression]                         Preconditions: agent acct

.maestro/JARKSA-4592-date-range-filter.yaml
  Journey: open a filters screen → tap a date / date-range field → pick → assert filled accent state
  Assertions: assertVisible the selected date value on the field
  Tags: [regression]                         Preconditions: agent acct
```
- **Subflows:** reuse `.maestro/subflows/` login + app-launch (`permissions: { all: allow }`) + dismiss-intro.
- **Test plan doc:** coding agent writes `docs/tests/JARKSA-4592/plan.md` mirroring this section.
- **TestIDs to add:** field-card / icon-tile / picker (`ms-search`, `ms-apply`, row checkboxes) / date-field testIDs on the components in T2–T8 (added in the implementation commit).
- **How E2E runs:** not pre-PR — via `gh workflow run android-e2e.yml -f apk_url=<url> -f branch=<branch>` once an APK is hosted (developer triggers).

## Risks & Mitigations
```
Risk: The field system is shared — a restyle can visually regress many screens at once.
Mitigation: Restyle in place behind the same props/structure (no API change); smoke-flow AddTask + a filters screen + the picker before merge.

Risk: Double borders where a DynamicViewHelper wrapper AND the component both draw a card.
Mitigation: T9 makes the bottom-sheet & date wrappers layout-only; selection-field wrapper (shared inputView) left intact because its component is borderless. Verified per field type.

Risk: Hardcoding the mockup's teal would break tenant theming.
Mitigation: All accent usages read TenantVariables.tenantVariables.primary; teal never committed.

Risk: RTL / Android padding regressions on restyled cards.
Mitigation: Preserve rowReverse/directionStyle + existing Android conditionals; eyeball one RTL build.
```

## Open Questions / Deferred
- **qa.md / dedicated QA plan** — owner: QA lead; the Maestro flows above are the QA coverage; a separate QA-planning doc is out of scope here.
- **testID naming finalization** — owner: coding agent at implementation time (follow the kebab-case `JARKSA-4592-*` convention).
