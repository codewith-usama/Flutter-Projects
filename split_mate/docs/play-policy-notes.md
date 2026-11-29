# Play policy review notes

Reviewed against official pages on 20 September 2026. Re-check again on the actual submission date.

- New phone/tablet apps and updates submitted from 31 August 2026 must target Android 16 / API 36 or higher. SplitMate targets 36. Source: <https://support.google.com/googleplay/android-developer/answer/11926878>
- Apps targeting Android 16 cannot opt out of edge-to-edge, and predictive-back animations are enabled by default on Android 16 devices. SplitMate uses safe-area-aware Flutter layouts and the supported predictive-back transition, but physical-device testing remains required. Source: <https://developer.android.com/about/versions/16/behavior-changes-16>
- Every app needs an accurate Data safety section consistent with its privacy policy and included SDK behavior. Source: <https://support.google.com/googleplay/android-developer/answer/10144311>
- All published apps must complete the Financial features declaration, including apps that declare they provide none of the listed financial features. On the current implementation, SplitMate should select “My app doesn't provide any financial features.” Source: <https://support.google.com/googleplay/android-developer/answer/13849271>
- Minimum-scope system alternatives such as Sharesheet are preferred to sensitive permissions. SplitMate requests no Contacts or broad media permission. Source: <https://support.google.com/googleplay/android-developer/answer/16935362>
- Personal developer accounts created after 13 November 2023 currently need a closed test with at least 12 testers continuously opted in for at least 14 days before applying for production access. Source: <https://support.google.com/googleplay/android-developer/answer/14151465>
