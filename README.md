# ClearRoot — Native iOS Cold-Turkey Nicotine Quit Tracker

A local-first native SwiftUI iPhone app built around **1:1 real-world timelines**:

- **Real Plant Growth Cycle:** Choose **Sweet Basil (30 days)**, **Cherry Tomato (60 days)**, or **Mammoth Sunflower (90 days)**. Your plant grows day-for-day on its actual botanical schedule while the sky clears over your first 7 days. Harvest completed plants to your Greenhouse shelf and plant the next without losing your quit streak.
- **Real Body Renewal Clocks & Daily Fun Facts:** Track genuine human recovery clocks (12h carbon monoxide clear, 72h zero nicotine, 14d taste bud renewal, 28d outer skin turnover, 60d lung cilia, 90d dopamine reset, 120d full red blood cell turnover, 365d cardiovascular milestone) plus unique daily "What's Changing Today" cards.
- **Life Time Reclaimed & Money Saved:** Supports **Cigarettes**, **Vaping**, and **Nicotine Pouches**, tracking cash kept toward a custom personal reward plus estimated life time reclaimed.
- **3-Minute Craving Rescue:** Guided 4-4-6 calming breathing wave with iPhone haptics and trigger logging.

---

## Install on Your iPhone (Free — No App Store or \$99 Developer Account)

### Option A: Download `ClearRoot.ipa` from GitHub Actions & Sideload with SideStore (Mac or Windows)
1. Open the **Actions** tab in this GitHub repository and click the latest **Build iOS IPA** run.
2. Under **Artifacts**, download **`ClearRoot-iOS-IPA`** and unzip it to get **`ClearRoot.ipa`**.
3. Install **SideStore** onto your iPhone once using a Mac or Windows PC (follow [sidestore.io](https://sidestore.io)).
4. Open **ClearRoot.ipa** in SideStore on your iPhone (or tap **+** in SideStore → select `ClearRoot.ipa`).
5. SideStore signs it with your free Apple ID and installs ClearRoot right onto your Home Screen. Refresh once every 7 days directly on your iPhone over Wi-Fi (no computer needed after day 1).

### Option B: Build Directly in Xcode (Mac)
```bash
brew install xcodegen
xcodegen generate
open ClearRoot.xcodeproj
```
Select your iPhone in Xcode, pick your personal Apple ID under **Signing & Capabilities**, and press **Run (`⌘R`)**.
