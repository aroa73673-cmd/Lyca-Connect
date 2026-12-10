# Known Limitations

These are iOS platform restrictions, not bugs. The app is honest about
each of them in the UI.

1. **No signal strength.** iOS does not expose signal strength (dBm or a
   bars value) to third-party apps. The app shows "Not available on iOS".
2. **No hotspot control.** Apps cannot switch Personal Hotspot on or off.
   The app guides you through Settings and opens the Settings app via the
   public `openSettingsURLString` API only. There is no deep link to the
   Personal Hotspot page.
3. **No hotspot state or clients.** iOS does not expose whether the
   hotspot is on, or how many devices are connected. The Hotspot checklist
   is stored locally and confirmed by you; it is not live hotspot status.
   The app never shows a connected-devices count.
4. **No total data usage.** iOS does not share total cellular usage with
   apps. Analytics shows only (a) bytes from speed tests the app itself
   ran, and (b) usage figures you enter manually — each labelled by source.
5. **No ICMP ping.** iOS does not allow ICMP ping from apps. Latency is
   measured as TCP connect time and labelled as such.
6. **No Lyca account access.** The app does not log into any Lyca account
   and cannot read your plan allowance, balance or contract from the
   carrier. Plan details, cycle dates and usage allowances are entered by
   you.
7. **Tethering terms.** Whether Personal Hotspot use is included in your
   plan is governed by your Lyca plan terms. The app does not know your
   contract terms — check your plan or contact Lyca support via
   lycamobile.co.uk.
8. **Carrier info on simulator.** Carrier name and radio technology come
   from CoreTelephony and are empty on the simulator; they appear on a
   real device with a SIM.
9. **Widgets are snapshots.** A WidgetKit widget cannot run network tests or
   monitor connectivity in the background. The widgets show only the last
   snapshot the app recorded while it was running; when iOS has not provided
   a fresh snapshot they show an honest fallback. Widget refresh timing is
   controlled by iOS.
10. **Widget snapshot sharing.** The project intentionally declares no App
    Group capability so it can be signed with any Apple Account, including a
    free Personal Team. Widgets therefore show their built-in fallback state
    instead of the app's latest snapshot. The app itself is unaffected.
11. **Automation limits.** App Intents and Shortcuts can open screens and
    run non-data diagnostics. They cannot run a speed test without your
    approval, switch Personal Hotspot, or read carrier-exposed signal or
    usage values because iOS does not provide them.
12. **Background monitoring.** Connectivity history is recorded only while
    the app is running. iOS suspends background continuous monitoring.
13. **App icon / launch logo.** Icon PNGs and `LaunchLogo.png` are
    supplied separately by the project coordinator and are not in this
    repo yet.
