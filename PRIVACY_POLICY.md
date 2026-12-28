# Privacy Policy - Stream Link Saver

**Last updated:** December 28, 2026

## Overview

Stream Link Saver ("the Extension") is a Chrome and Firefox extension that writes an HTTP or HTTPS media link into a `.strm` text file that you choose to save. This policy explains what data the Extension can access, how that data is used, and how it is protected.

## Data Collection

**The Extension does not collect, sell, share, or transmit personal data to the developer or to any third-party service.**

The Extension has no analytics, tracking, advertising, accounts, or remote servers. It writes a text file on your device. It does not download, copy, or inspect the media behind the link.

## Data Access

The Extension accesses the following data only to provide its save feature.

### Selected Link and Page Information

When you save a link, the Extension may read:

- **Media URL** - the address of the HTTP or HTTPS link you picked, or the URL you pasted into the popup.
- **Link label** - the visible text of the link, used to build a readable filename.
- **Page URL** - used as a fallback source for the filename.

The Extension writes the URL as plain text into the `.strm` file. It does not send the URL or the page address to the developer or to any other server.

### Settings

The Extension stores your settings in the browser's extension storage:

- Save folder, relative to Downloads.
- Notification preference.

These settings stay on your device and are not transmitted anywhere.

### Downloads

When you save a link, the Extension sends the `.strm` file to the browser's downloads system. It uses the browser's download API only to start the download and to know when it has finished.

## Permissions

| Permission | Why it is needed |
|---|---|
| `contextMenus` | Adds the **Save Stream Link** item to the right-click menu. |
| `downloads` | Saves the `.strm` file to your device. |
| `storage` | Keeps your save folder and notification settings. |
| `notifications` | Shows the optional notice after a link is saved. |
| `tabs` | Reads the page address when the filename needs it. |
| `activeTab` | Gives the popup access to the current tab when you open it. |
| Access to HTTP and HTTPS pages | Lets the extension read the label of the link you right-click, so the filename is readable. |

## Data Sharing

The Extension does not share data with third parties. It does not use remote code. It does not collect browsing history, keystrokes, passwords, or form data.

## Changes to This Policy

If this policy changes, the updated version will be published in this repository with a new "Last updated" date.

## Contact

For privacy questions, open an issue at [github.com/mhasanbogura/streamlinksaver](https://github.com/mhasanbogura/streamlinksaver/issues).
