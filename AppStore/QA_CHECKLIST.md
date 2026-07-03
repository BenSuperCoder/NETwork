# NETwork App Store QA Checklist

## Clean Install

- [ ] Install the archived Release build on a clean macOS user account.
- [ ] Launch NETwork for the first time.
- [ ] Confirm the app icon, app name, menu bar name, and Dock behavior look correct.

## Account

- [ ] Create a local account with username and display name.
- [ ] Confirm email is optional.
- [ ] Edit display name and email.
- [ ] Delete the local account.
- [ ] Confirm drafts remain after account deletion.

## Drafts

- [ ] Create a blank draft from Library.
- [ ] Confirm autosave status changes from unsaved to saved.
- [ ] Relaunch and confirm the draft persists.
- [ ] Edit an existing draft and confirm autosave.
- [ ] Delete one draft.
- [ ] Delete all drafts.

## Ideas And Tokens

- [ ] Create an account.
- [ ] Start a draft from Ideas.
- [ ] Write 19 words and confirm no reward is issued.
- [ ] Write 20 words and confirm tokens are earned on save.
- [ ] Continue to 40 words and confirm another reward block is issued.
- [ ] Confirm tokens are not awarded for blank drafts.
- [ ] Confirm token shop items unlock only when balance is sufficient.

## Library

- [ ] Search by title.
- [ ] Search by body text.
- [ ] Search by idea prompt.
- [ ] Sort by recently updated.
- [ ] Sort by created date.
- [ ] Sort by title.
- [ ] Sort by word count.

## Settings

- [ ] Switch between system, light, and dark themes.
- [ ] Adjust writing font size.
- [ ] Toggle word count.
- [ ] Toggle character count.
- [ ] Toggle focus mode.
- [ ] Change default draft title.
- [ ] Reset settings.

## Backup

- [ ] Export draft backup to a user-selected location.
- [ ] Import a valid backup.
- [ ] Import a malformed JSON file and confirm a useful error is shown.
- [ ] Import a duplicate backup and confirm duplicate IDs are handled.

## Release

- [ ] Run unit tests.
- [ ] Archive a Release build with the production Apple Developer team.
- [ ] Validate the archive in Xcode Organizer.
- [ ] Upload the archive to App Store Connect.
- [ ] Confirm App Store Connect metadata, screenshots, privacy answers, and review notes are complete.

