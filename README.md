# Fix: links open in the Dual apps Chrome on Xiaomi HyperOS

## Problem

HyperOS can install a second Chrome in the Dual apps space (Android user 999), even though Chrome was never enabled there. Links tapped in normal apps such as WhatsApp or Signal then open in that copy, although the main Chrome is the default browser.

- Disabling the copy is refused: `Cannot disable system packages`.
- Removing it works only until the next restart, when HyperOS installs it again. This command also permanently deletes that copy's data:

  ```bash
  adb shell pm uninstall --user 999 com.android.chrome
  ```

## How the app fixes it

**Link to Chrome** is a tiny app that you set as the default browser:

1. You tap an `http` or `https` link, and Android sends it to Link to Chrome.
2. Link to Chrome passes it to `com.android.chrome` from the main space.
3. The link opens in the main Chrome, even while the dual copy is installed.

The first time, HyperOS may show an "Open with" window with the dual Chrome (small orange badge) and Link to Chrome. Tick **Remember my choice** and tap **Link to Chrome**. After that, links open directly.

The app has no permissions and no internet access, and it stores nothing. It needs no root, Shizuku or debugging. All of its code is in [Forward.java](src/app/linkfix/Forward.java).

## Install

1. Download [link-to-chrome.apk](link-to-chrome.apk) on the phone and open it.
2. Allow installing from that app if asked. Xiaomi may warn about an unknown developer.
3. In **Settings > Apps**, open the default apps page and set **Browser** to **Link to Chrome**.
4. Turn the permission to install unknown apps off again.

SHA-256 of the APK:

```
b311d02bc7ea459309f25d23c69417f782d6ecb48fb0ef4a466b4e735f27c2b3
```

## Undo

Set **Browser** back to Chrome and uninstall Link to Chrome.

## Tested

Redmi Note 12 Pro+ 5G (22101316UG), Android 14, HyperOS OS2.0.17.0.UMOEUXM, with links from WhatsApp.

**Not verified yet:** behaviour after a restart, and links from other apps. Apps that open Chrome by its package name bypass this fix.

## Build

[build.sh](build.sh) needs a JDK and the Android SDK (a platform and build-tools). **The script has not been run yet.** It signs with a new local key, so uninstall the prebuilt app before installing your own build.

```bash
ANDROID_HOME=/path/to/sdk ./build.sh
```
