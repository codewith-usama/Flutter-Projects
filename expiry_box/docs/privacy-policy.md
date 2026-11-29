# ExpiryBox privacy policy (draft)

Last updated: 19 September 2026

ExpiryBox is a local-first expiry and warranty tracker. It does not require an account and does not operate an application server.

## Data stored on your device

ExpiryBox stores the information you enter: item titles, categories, expiry dates, optional start or purchase dates, notes, archive state, and reminder settings. When you explicitly select a photo or document through a system picker, ExpiryBox copies that file into its private application storage and stores its display name, type, size, and internal reference.

## Data collection and sharing

ExpiryBox does not transmit, sell, share, or analyze your items, notes, reminders, or attachments. The app contains no advertising, analytics, crash-reporting, account, cloud-sync, or tracking SDK. It does not contact an application-controlled endpoint.

The operating system processes system picker interactions and local notification scheduling. Installed applications may receive a temporary secure content reference when you explicitly open an attachment. Their handling is governed by their own privacy practices.

## Permissions

On supported Android versions, ExpiryBox asks for notification permission only when you save an enabled reminder. If permission is denied, item tracking continues to work. Reboot-completed capability lets Android restore scheduled local reminders after a restart. ExpiryBox does not request broad photo/video access, all-files access, camera, location, contacts, calendar, microphone, or exact-alarm permission.

## Retention and deletion

Data remains on the device until you delete an item, clear app data, or uninstall the app. Archiving does not delete an item. Deleting an item removes its local records, cancels pending reminders, and attempts to delete its app-owned attachment copies. Export is not an app feature in this release. ExpiryBox disables Android cloud backup and device-transfer backup for its private data.

## Notifications

Reminder notifications contain an item title and relative timing. Depending on device settings, this may appear on the lock screen. You can disable notifications or change lock-screen visibility in system settings.

## Security

Attachments live in app-private storage and are not exposed as raw internal paths by the UI. Local storage is not marketed as a vault and is not protected by a separate app-specific encryption key in v1. Device security, backups, rooted devices, and third-party applications used to open files are outside ExpiryBox's control.

## Children

ExpiryBox is a general organization tool and is not designed to collect information from children.

## Changes and contact

This draft must be published at a stable public URL before Play submission. Add the publisher's legal name and support email here before publication. Material changes will update the date above.
