# 📱 iTunes + SmartSwitch Backup Relocator by Zulali

Move Apple iTunes and Samsung Smart Switch device backups to
another drive using folder junctions while preserving existing
backups.

---

## 📋 Overview

iTunes + SmartSwitch Backup Relocator is built for phone repair
technicians who run repeat device backups on customer phones.
It keeps existing backups intact and creates Windows folder
junctions so Apple iTunes (and Apple Devices) and Samsung Smart
Switch store backups on a chosen target drive instead of C:.

---

## ✨ Features

- **⚡ Dual-App Support:** Redirects both Apple iTunes and Samsung
  Smart Switch backup locations from one installer.
- **🛡️ Backup Preservation:** Keeps existing backup data intact
  before creating or removing folder junctions.
- **🔗 Native Folder Junctions:** Uses Windows folder junctions so
  iTunes and Smart Switch keep working without manual app edits.
- **🧹 Clean Uninstaller:** Includes `Relocator Uninstaller.cmd` to
  remove folder junctions cleanly while preserving existing
  backups.
- **📊 Clear Summary Flags:** Reports `Folder Junctions: Created`,
  `Folder Junctions: None Created`, or `Folder Junctions: Removed`,
  followed by `Installation sequence completed.` or `Uninstallation sequence completed.`

---

## ⚙️ How It Works

1. **🔍 Pre-Check:** `Relocator Installer.cmd` checks existing backup
   folders and confirms the target drive or folder path before
   making any changes.
2. **🛡️ Backup Preservation:** Prints `Preserving existing backups and creating new folder junctions...` so existing backup files stay
   protected.
3. **🔗 Junction Creation:** Links the default iTunes and Smart Switch
   backup folders to your chosen destination drive or folder.
4. **✅ Completion Summary:** Prints the Folder Junctions status line
   followed by `Installation sequence completed.`
5. **🧹 Removal Flow:** `Relocator Uninstaller.cmd` prints `Preserving existing backups and removing folder junctions...`, removes the
   junctions, prints `Folder Junctions: Removed`, and finishes with
   `Uninstallation sequence completed.`

---

## 📦 Contents

- 📄 `Relocator Installer.cmd` (creates backup folder junctions)
- 📄 `Relocator Uninstaller.cmd` (removes backup folder junctions)
- 📄 `LICENSE.txt` (separate MIT license file)
- 📄 `Readme.txt` (this documentation file)

---

## ▶️ Usage

1. 🛑 Close iTunes, Apple Devices, and Samsung Smart Switch
   completely before running either script.
2. ▶️ Run `Relocator Installer.cmd` as Administrator and choose the
   destination drive or folder for your backups.
3. ✅ Wait for `Installation sequence completed.` before reopening
   iTunes or Smart Switch.
4. 🧹 **Removal:** Close both apps, run `Relocator Uninstaller.cmd` as
   Administrator, and wait for `Uninstallation sequence completed.`

---

## 💻 Requirements

- 🪟 Windows 10 or Windows 11
- 🛡️ Administrator privileges (required to create and remove
  folder junctions)
- 💾 A dedicated drive or folder with enough free space for
  multiple customer device backups
- 📱 Apple iTunes (or Apple Devices) and/or Samsung Smart Switch

---

## 📌 Notes

- ⚠️ Close backup apps before running either script so active
  backup files are not locked.
- 💡 Existing backups are preserved during both installation and
  uninstallation.
- 💡 External backup drives should stay connected under the same
  drive letter whenever you back up or restore a customer device.
- 📜 License terms are kept separately in `LICENSE.txt`.

---

## 🛠️ Troubleshooting

- **🔧 Junction not created:** Confirm the script was run as
  Administrator and that the target drive is connected and
  writable.
- **🔧 Folder in use error:** Close iTunes, Apple Devices, Samsung
  Smart Switch, and any File Explorer windows open inside the
  backup folder, then run the script again.
- **🔧 Backup not seen after reconnect:** Verify your external drive
  still uses the same drive letter selected during setup.

---

## ⚠️ Disclaimer

All materials provided here are offered **"as is"**, without warranty of any kind, express or implied, under the terms of the included MIT License.

- **Use at Your Own Risk:** Using or applying any of these materials may alter files, settings, or behavior. Always back up your important data and review documentation before use.
- **Limitation of Liability:** The author (Zulali) shall not be held liable for any data loss, damages, disruptions, or unintended consequences resulting from the use, misuse, or inability to use these materials.
- **No Affiliation:** All projects provided here are independent creations and are not affiliated with, endorsed by, or sponsored by any third parties.
- **Trademarks & Third-Party Components:** All product names, logos, and brands are property of their respective owners. Any bundled or referenced third-party components remain subject to their own respective licenses. Users are solely responsible for complying with all applicable third-party terms.

---

## 🏷️ About

```text
===================================================================
                   _____ _____ __    _____ __    __
                  |__   |  |  |  |  |  _  |  |  |  |
                  |   __|  |  |  |__|     |  |__|  |
                  |_____|_____|_____|__|__|_____|__|

PROJECT: iTunes + SmartSwitch Backup Relocator
VERSION: v0.79 by Zulali 12/12/2026
===================================================================
```


### 📝 Changelog

- v0.79 (12/12/2026): Initial baseline release.

---

## 🖥️ Screenshots

![](./iTunes%20%2B%20SmartSwitch%20Backup%20Relocator%20v0.79%20%5BInstaller%5D%20Warning.png)

> **1. Relocator Installer — Warning (`Relocator Installer.cmd`):** Reminds you to close Apple iTunes, Apple Devices, and Samsung Smart Switch before continuing, and explains how existing `C:` backups are preserved as `Backup_C_Drive` and `SmartSwitch_C_Drive`.

<br>

![](./iTunes%20%2B%20SmartSwitch%20Backup%20Relocator%20v0.79%20%5BInstaller%5D.png)

> **2. Relocator Installer — Menu (`Relocator Installer.cmd`):** Detects installed backup apps (`Apple iTunes`, `Apple Devices`, and `Samsung Smart Switch`) and lets you choose which ones to relocate.

<br>

![](./iTunes%20%2B%20SmartSwitch%20Backup%20Relocator%20v0.79%20%5BInstaller%5D%20Success.png)

> **3. Relocator Installer — Completed (`Relocator Installer.cmd`):** Confirms existing backups are preserved, reports `Folder Junctions: Created`, and prints `Installation sequence completed.`

<br>

![](./iTunes%20%2B%20SmartSwitch%20Backup%20Relocator%20v0.79%20%5BUninstaller%5D.png)

> **4. Relocator Uninstaller (`Relocator Uninstaller.cmd`):** Removes the folder junctions cleanly while preserving existing backups, reports `Folder Junctions: Removed`, and prints `Uninstallation sequence completed.`
