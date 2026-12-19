# Chapter 1: Setting up your Mac

**What you'll do:** install Xcode (Apple's free app-building tool), sign in with your Apple Account, and download the Food Friend project.
**Time:** about 1 to 2 hours, most of it waiting for Xcode to download.
**By the end:** the Food Friend project is open in Xcode on your Mac.

## Step 1: Check your Mac is up to date

Xcode needs a recent version of macOS.

1. Click the  Apple menu at the top-left of the screen and choose **System Settings**.
2. Click **General**, then **Software Update**.
3. If an update is offered, install it and restart.

> **What just happened?** Each version of Xcode only works with recent versions of macOS. This course works with Xcode 26 or newer. If the App Store says your Mac is too old for the newest Xcode, check [Apple's Xcode system requirements page](https://developer.apple.com/xcode/system-requirements) to see which version fits your Mac.

## Step 2: Install Xcode

1. Open the **App Store** app (the blue icon with an "A").
2. Search for **Xcode**.
3. Click **Get**, then **Install**. Sign in with your Apple Account if asked.
4. Wait. Xcode is very large (several gigabytes), so this can take an hour or more. Keep the Mac plugged in and awake.

> 📸 *Screenshot to add: the Xcode page in the App Store.*

## Step 3: Open Xcode for the first time

1. Open **Xcode** from your Applications folder or with Spotlight (press ⌘ + Space, type "Xcode", press Return).
2. A window asks which **platforms** to install. Make sure **iOS** is ticked, then click **Download & Install**. This downloads the Simulator (the pretend iPhone).
3. If asked, agree to the license and enter your Mac password so Xcode can finish setting up.

> **What just happened?** Xcode itself is only the tool. The "iOS platform" is the extra piece that knows how to build apps for iPhone and includes the Simulator.

## Step 4: Add your Apple Account to Xcode

Xcode needs your Apple Account to put apps on a real iPhone.

1. In Xcode's menu bar, choose **Xcode → Settings…**
2. Click the **Accounts** tab.
3. Click the **+** button at the bottom-left, choose **Apple Account**, and sign in.

You should now see your name with **(Personal Team)** next to it. This free "team" lets you run your own apps on your own iPhone.

> 📸 *Screenshot to add: Xcode Settings → Accounts with a Personal Team listed.*

## Step 5: Download the Food Friend project

The project lives on **GitHub**, a website that stores code. You'll *clone* it, which means downloading a full copy, including its history.

1. Open Xcode. On the welcome window, click **Clone Git Repository…** (or choose **Integrate → Clone…** from the menu bar).
2. Paste the project's address: `https://github.com/shors88/food-classification`
3. Click **Clone**, choose a place to save it (your Desktop or Documents folder is fine), and click **Clone** again.
4. When it finishes, Xcode opens the project. If it asks whether to trust it, click **Trust and Open**.

> **What just happened?** You now have every file in the project on your Mac. Git also downloaded the *history*: every saved version of the project, so you can jump to the finished code for any chapter.

## Step 6: Take a quick look around Xcode

Xcode's window has three main areas:

- **Left (Navigator):** the list of files in the project. Click the folder icon at the top if you don't see it.
- **Middle (Editor):** the code of whichever file you click.
- **Right (Inspector) and Canvas:** details about the selected item, and a live **Preview** of the screen you're editing.

Click `FoodFriend` → `Views` → `StartView.swift` in the Navigator. You'll see the code for the app's first screen in the middle, and a preview of it on the right. If the preview is paused, click **Resume** or the ↻ button above it.

> 📸 *Screenshot to add: Xcode with StartView.swift open and the preview showing.*

## Jumping to a chapter's finished code

Each chapter's finished code is saved as a **branch** (a named copy of the project) such as `chapter-03`. If you get stuck, you can switch your copy to that version:

1. Open **Terminal** (⌘ + Space, type "Terminal").
2. Type `cd ` (with a space), drag the project folder from Finder into the Terminal window, and press Return.
3. Type `git checkout chapter-03` and press Return (use the chapter you want). To come back to the newest version, type `git checkout main`.

## Common problems

- **"Xcode can't be installed on this Mac."** Your macOS is too old. Go back to Step 1 and update.
- **The download seems stuck.** It's normal for the progress bar to pause for long stretches. Check you have at least 40 GB free (Apple menu → About This Mac → More Info → Storage).
- **No "Personal Team" appears.** Remove the account (the − button) and add it again in Step 4.
- **"Clone" fails.** Check the address in Step 5 is exactly right and that you're online.

**Next:** [Chapter 2: Your first iPhone app](02-your-first-iphone-app.md)
