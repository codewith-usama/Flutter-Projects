# Google Play Data safety draft

This draft reflects version 0.1.0+1. Re-check the final AAB and current Play questionnaire before submission.

## Collection and sharing

- Data collected by the developer: **No**. User-entered items, notes, reminders, and attachment copies remain on the device and are not transmitted to the developer.
- Data shared with third parties by the developer: **No**.
- Data processed ephemerally off device: **No application-controlled processing**.
- Account creation: **Not supported**.
- Ads: **None**.
- Analytics/tracking: **None**.

## Local data inventory

| Data | Purpose | Location | Retention |
|---|---|---|---|
| Titles, categories, dates, notes | App functionality | Local SQLite database | Until item deletion, app-data clearing, or uninstall |
| Reminder settings and notification IDs | Local reminders | Local SQLite database and OS scheduler | Until edit/delete/archive, app-data clearing, or uninstall |
| User-selected attachment copies | App functionality | App-private storage | Until item/attachment deletion, app-data clearing, or uninstall |
| Theme/default reminder settings | App customization | Platform preferences | Until app-data clearing or uninstall |

## Security practices

- No network transmission by app code.
- System Photo Picker/document picker limits source access to explicit selections.
- Private application storage is used for copied attachments.
- No broad storage or exact-alarm permission.
- Deletion is available in app; a standalone account-deletion URL is not applicable because there are no accounts.

## Required release confirmation

Confirm Play's treatment of local-only data and platform SDK behavior from the final dependency set. Android Auto Backup and device-transfer backup are explicitly disabled for private app data; re-check this in the final merged manifest.
