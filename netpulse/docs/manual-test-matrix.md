# Manual Android smoke matrix

Record device/OS/build and pass/fail evidence for each row before release.

| Scenario | Expected result | Status |
| --- | --- | --- |
| Wi-Fi online | Interface Wi-Fi; independent reachability succeeds | Not verified |
| Wi-Fi to cellular | Generation changes; in-flight run becomes visibly stale | Not verified |
| Online to offline | Offline state; probes fail factually without crash | Not verified |
| Captive/no-internet network | Interface available; reachability not reported as healthy | Not verified |
| VPN active | VPN retained/preferred while underlying transports remain internal | Not verified |
| Ethernet | Ethernet transport shown | Not verified |
| IPv6-only/NAT64 | addresses wrap; reachability/DNS/TCP behave safely | Not verified |
| App background/resume | callback lifecycle remains correct; no duplicate probe | Not verified |
| Network change during diagnostic | unfinished results are stale and never combined | Not verified |
| DNS invalid inputs | schemes, paths, ports, IPs, dotless and `.local` rejected | Not verified |
| DNS public A/AAAA | grouped answers and duration; bounded history | Not verified |
| Repeated runs | no socket/callback/memory growth | Not verified |
| Android 16 predictive back | back navigation behaves correctly | Not verified |
| Light/dark/system themes | readable contrast and correct persistence | Not verified |
| 320–360 dp width, 1.0/1.5/2.0 text | no clipped critical content or overflow | Not verified |
| Tablet portrait/landscape | navigation rail and constrained content are usable | Not verified |
| TalkBack | status/results read logically; chart has text alternative | Not verified |
