# Stream Link Saver

**Stream Link Saver** writes any HTTP or HTTPS media link from a web page into a small `.strm` file. It has a right-click menu item, a compact popup for pasted URLs, a Downloads-relative save folder, and optional save notifications. It does not download, inspect, or redistribute the media.

> Use this software only for links and media you are allowed to access, and follow the terms and policies of each website.

## Package contents

The release archive is named `StreamLinkSaver.zip`. After extraction, it contains the following top-level folders:

| Entry | Purpose |
|---|---|
| `Stream Link Saver/Chrome/` | Chrome/Chromium MV3 extension build. |
| `Stream Link Saver/Firefox/` | Firefox MV3 extension build. |

## Requirements

- Google Chrome, Chromium, or a Chromium-based browser.
- Mozilla Firefox version 109 or newer.
- No account, server, or extra software is needed.

## Step 1: Extract the archive

Extract the ZIP to a permanent local folder. Do not load the extension directly from inside the ZIP. Keep the extracted folder in a stable location because the browser loads files from the selected directory.

```text
StreamLinkSaver.zip/
└── Stream Link Saver/
    ├── Chrome/
    └── Firefox/
```

## Step 2: Install in Chrome or Chromium

1. Open `chrome://extensions`.
2. Turn on **Developer mode**.
3. Click **Load unpacked**.
4. Select the `Stream Link Saver/Chrome/` folder.
5. Pin **StreamLink Saver** from the extensions menu so its icon stays visible.

To update, replace the folder with the new build and click the **Reload** button on the extension card.

## Step 3: Install in Firefox

For testing or local use:

1. Open `about:debugging#/runtime/this-firefox`.
2. Click **Load Temporary Add-on**.
3. Select `manifest.json` inside `Stream Link Saver/Firefox/`.

Firefox temporary add-ons remain installed until you remove them or Firefox restarts. A permanent installation needs a build signed by Mozilla. The released Firefox folder is unsigned.

## Step 4: Use it

1. Open any web page with a media link.
2. Right-click an HTTP or HTTPS link and choose **Save Stream Link**.
3. Or open the popup, paste a URL, and select **Save Stream Link**.
4. The `.strm` file is written to your Downloads folder.

The `.strm` file holds the media URL as text. Your media player reads the URL when it opens the file. The menu item appears only for HTTP and HTTPS links. After you load or reload the extension, refresh the page where you want to right-click a link.

## Settings

Click the gear button in the popup header, or open the extension options page, to change:

- **Default location** - a fixed Downloads-relative folder, for example `Downloads/` or `Downloads/Direct Link`.
- **Notifications** - show or hide the notification when a link is saved.

You can also edit `Extension/Chrome/config.js` before loading the extension, then click **Reload** on the extension card. Settings are stored in the browser's extension storage. Chrome and Firefox keep separate settings because they are separate browser profiles.

## Privacy

The extension reads the link you pick and writes a text file in your Downloads folder. Media URLs are never uploaded to the developer or to a third-party service. See [PRIVACY_POLICY.md](PRIVACY_POLICY.md).

## Build and release

The source uses plain JavaScript, HTML, and CSS, with no package install or build step for the extension itself.

```bash
# Rebuild the Firefox folder from the Chrome folder and create dist/StreamLinkSaver.zip
./build.sh

# Bump the version, rebuild, and publish a GitHub release (needs GitHub CLI login)
./release.sh v1.9.21
```

`Extension/Chrome/` is the source build. `build.sh` copies it to `Extension/Firefox/` and rewrites the Firefox manifest: it uses a Firefox background page with `config.js` and `firefox-background.js`, and adds the Gecko add-on ID `streamlinksaver@mhasanbogura.github.io`.

Every GitHub release uses the tag `vX.Y.Z`, the title `Stream Link Saver X.Y.Z`, and the fixed asset name `StreamLinkSaver.zip`, matching the Image Downloader release style.

## License

MIT License. See [LICENSE](LICENSE).
