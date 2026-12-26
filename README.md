# OwnPass Safari extension

A Manifest V3 extension for Safari on macOS that signs in to your OwnPass server, fills logins, offers to save them, and adds and edits items. It uses
[`@ownpass/web-core`](https://github.com/ownpass/web-core) for the API client, the crypto, the vault and the Lit screens
for logging in, unlocking and generating passwords, and [`@ownpass/design-system`](https://github.com/ownpass/design-system)
for the components.

It is the Chrome code of [`ownpass/chrome-extension`](https://github.com/ownpass/chrome-extension) with a Safari manifest (a background event
page, no `offscreen`) and a small Mac app around it, which also writes the clipboard (`native/`). Changes are made in all the extensions.

Status: not yet tried in Safari.

## Build

The extension, on any computer:

    docker build -t ownpass-extension .
    mkdir -p dist
    docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD/dist:/repo/safari-extension/dist" ownpass-extension

The app around it needs a Mac with Xcode and Node 24:

    npm ci && npm run build && ./package-app.sh

The result is `build/OwnPass.app`. GitHub Actions builds it too and attaches it to the run.

## Load it in Safari

The app is not signed with an Apple developer account, so Safari only takes it with unsigned extensions allowed.

1. Open `OwnPass.app` once. If macOS refuses, allow it under System Settings, Privacy & Security.
2. In Safari, turn on the developer features (Settings, Advanced), then allow unsigned extensions (Settings, Developer).
   Safari forgets this when it quits.
3. Turn OwnPass on under Settings, Extensions, and allow it on the websites you want.
4. Enter the address of your OwnPass web app (the API is expected under `/v1` there). HTTPS is required, except for
   `http://localhost` during development.

The server must have an account already. Setting up a server, accepting an invitation, recovery, and sharing items are done
in the web app.

After a new build, press the reload button of the extension. That locks it and ends its session.

## The number on the button

While unlocked, the toolbar button shows how many logins there are for the site of the tab.

## Right-click menu

Right-click a page to find "OwnPass":

- **Fill login** (on a field): with one login for the site it is filled at once, otherwise OwnPass opens.
- **Generate password**: copied, and filled in when you right-clicked a password field.
- **Open OwnPass**, to unlock, search and copy. A window without a toolbar, such as a sign-in popup, cannot show the
  popup: OwnPass then opens in a small window.
- **Lock OwnPass**.

The menu names no item, because Safari keeps the menus of extensions on disk.

## More than one website

A login is only filled on its exact address. When a site signs you in somewhere else, open OwnPass on the site and
choose "Use an existing one". The address is added under "Other websites" of the login, which can also be edited by
hand, one address on each line.

## Offer to save logins

On by default. Safari asks which websites the extension may see. Turn it off under Settings.
When you send a login form, a box in the top right of the page asks to save the login or to update the password of the
one you already have. The name, username, password and website can be corrected first. It is a page of the extension in a frame, which the website cannot read. The toolbar button shows
"+" until you answer. While locked it asks you to unlock first, in the OwnPass popup. The login is held in memory only, for 5 minutes.
"Never for this site" is remembered on this computer.

It can miss a sign in that uses no ordinary input fields or that sits in a frame. It is never offered for your OwnPass
server itself.

## What it asks for

| Permission | Why |
|---|---|
| `activeTab`, `scripting` | to read the address of the current tab and fill it, only after you clicked the OwnPass button or its menu item |
| `contextMenus` | for the right-click menu |
| all websites | to notice a login form you send, and to call the API of your server |
| `storage` | the server address, device token, trusted keys and seen revisions; the unlocked keys in memory only |
| `alarms` | to lock after 15 minutes and to clear the clipboard after 30 seconds |
| `clipboardWrite` | to copy from the popup |
| `nativeMessaging` | to let its own app copy a generated password and empty the clipboard |

With offer to save off, it runs no content script.

## How it keeps the vault

The background page does all the work with keys. Safari stops it when it is idle, so the unlocked keys and the session
tokens are kept in `chrome.storage.session`, which lives in memory and is gone when the browser closes (crypto-spec 8).
The decrypted items are not stored: they are fetched and decrypted again when the page starts. A password is only
sent to the popup when you copy it or open the item, and a page only ever receives the username and password you chose to fill.

Filling needs the page to have the same scheme, host and port as the website of the item. An address without a scheme
means HTTPS. Only the top frame is filled, and the form is never submitted.

## Tests

    docker build -t ownpass-extension .
    docker run --rm ownpass-extension sh -c "npx vitest run && npx tsc"

The Swift handler and the Mac app have no tests.

## Licence

See [LICENSE.md](LICENSE.md). It is an interim licence.
