# Steam Chat Plus (STC+)

**Make Steam Chat better.** Steam Chat Plus adds extra features and quality-of-life improvements that the standard Steam Chat experience doesn't offer.

> **Heads-up:** STC+ is an independently developed project and is still evolving. You may run into bugs. If something breaks, please report it with as much detail as possible.

## Downloads

Get the latest version from the [SteamChatPlus-Releases repository](https://github.com/Denver13UK/SteamChatPlus-Releases).

You can also browse the [main source-code repository](https://github.com/Denver13UK/SteamChatPlus).

## Installation

STC+ can be installed in **Google Chrome** and **Microsoft Edge**. The steps depend on the type of download you have.

### Google Chrome

1. Download the latest STC+ package from the releases page.
2. If the download is a ZIP file, right-click it and choose **Extract All…** (or use your preferred archive utility). Keep the extracted folder somewhere you won't accidentally delete it.
3. Open Chrome and enter `chrome://extensions` in the address bar.
4. Turn on **Developer mode** using the switch near the top-right corner.
5. Click **Load unpacked**.
6. Select the extracted STC+ folder — choose the folder that contains `manifest.json`, not the ZIP file or an outer folder.
7. STC+ should now appear in your extensions list. If Steam Chat is already open, refresh the page.

### Microsoft Edge

1. Download the latest STC+ package from the releases page.
2. If it is a ZIP file, extract it and keep the extracted folder in a safe, permanent location.
3. Open Edge and enter `edge://extensions` in the address bar.
4. Turn on **Developer mode** in the left-hand menu.
5. Click **Load unpacked**.
6. Select the extracted STC+ folder — the folder that contains `manifest.json`.
7. STC+ should appear in your extensions list. Refresh Steam Chat if it was already open.

## Updating STC+ without losing your data

**You usually do not need to uninstall STC+ to update it.** Uninstalling an extension can remove data stored by that extension, so updating the existing installation is the better option.

### If the download is a CRX file

1. Open `chrome://extensions` in Chrome, or `edge://extensions` in Edge.
2. Leave your existing STC+ installation installed. **Do not click Remove.**
3. Drag the new STC+ `.crx` file onto the extensions page.
4. Confirm the browser's prompt if one appears.

If the new package has the **same extension ID** as the installed version, the browser treats it as an update/replacement of that extension rather than a separate extension. Your extension data should remain available.

### If the download is a ZIP / unpacked folder

For an unpacked installation, keep using the **same extension folder and installation**:

1. Open the extensions page (`chrome://extensions` or `edge://extensions`).
2. Find STC+ and note the folder location shown in its details, if available.
3. Close Steam Chat tabs.
4. Replace the files inside the existing STC+ folder with the files from the new version. Keep a backup first, and make sure the updated folder still contains `manifest.json` at its top level.
5. Return to the extensions page and click the **Reload** button on the STC+ card.
6. Reopen or refresh Steam Chat.

This updates the existing unpacked extension in place. Keeping the same installation avoids the data loss risk associated with removing the extension and installing it as a new one. **Do not load the new folder as a second unpacked extension if your goal is to update the existing installation.**

> **Important:** Data is retained when the browser recognises the new files as an update to the same extension ID. Removing the extension first, changing to a different extension ID, or installing a separate copy can mean the old extension's data is not carried over. If your STC+ data matters to you, make a backup before updating.

## Troubleshooting

- **STC+ does not appear:** Check that Developer mode is enabled and that you selected the folder containing `manifest.json`.
- **Steam Chat still looks unchanged:** Refresh the Steam Chat tab after installing or updating.
- **The extension shows an error:** Open the extension card on the extensions page and check its error details. Make sure you downloaded and extracted the complete package.
- **You see two STC+ entries:** You may have loaded the update as a second unpacked extension. Avoid removing the original until you have confirmed which installation contains your data.

## Project links

- [Releases and downloads](https://github.com/Denver13UK/SteamChatPlus-Releases)
- [Main source code](https://github.com/Denver13UK/SteamChatPlus)
