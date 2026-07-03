# NETwork Improvements

- [x] Split `ContentView.swift` into focused files for models, store logic, catalog data, and individual views.
- [x] Add debounced auto-save for draft edits with a clear saved/unsaved status indicator.
- [x] Update the new draft screen title after first save so it reflects the saved draft or edit state.
- [x] Add Library search and sorting options for recently updated, created date, title, and word count.
- [x] Show token progress for idea drafts, such as words remaining until the next reward.
- [x] Polish account customization in Settings with separate logo/title groups, stronger selected states, and a profile preview.
- [x] Add unit tests for token reward behavior, including 19 words, 20 words, 40 words, shrinking text, and repeated saves.
- [x] Add draft import/export or backup support for local data portability.

## App Store Readiness

- [ ] Create and assign a complete Mac AppIcon set.
- [ ] Finalize public app metadata: category, copyright, display name, description, screenshots, keywords, and support URL.
- [ ] Confirm the final public app name and bundle identifier.
- [ ] Complete App Store Connect privacy disclosures for the local-only data model.
- [ ] Run manual QA on a clean Mac install: account creation, drafting, import/export backups, token purchases, and relaunch persistence.
- [ ] Archive a Release build using the production Apple Developer team.
- [ ] Review whether the macOS deployment target should be lowered from `26.5`.
