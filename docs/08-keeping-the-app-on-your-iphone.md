# Chapter 8: Keeping the app on your iPhone, and how app stores work

**What you'll learn:** how apps get onto iPhones, what the free option can and can't do, and what it takes to publish on the App Store.
**Time:** about 20 minutes.

## How an app gets onto an iPhone

Apple only lets an iPhone open apps it can trust. Every app must be **signed**: stamped with a certificate that says who made it. There are three main ways to get an app onto a phone:

| Way | Cost | Who can install it | How long it lasts |
| --- | --- | --- | --- |
| **Xcode with a free Personal Team** (what this course uses) | Free | Your own devices, plugged into your Mac | 7 days, then reinstall |
| **TestFlight** (Apple's beta-testing app) | Apple Developer Program, $99 per year | Up to 10,000 testers by invite link | 90 days per build |
| **App Store** | Apple Developer Program, $99 per year | Anyone | As long as you keep it there |

## Living with the free option

The free Personal Team is perfect for learning and for demos:

- **Reinstall every 7 days.** After 7 days the app stops opening. Plug the iPhone in, open the project in Xcode, choose your iPhone, and press **▶ Run**. Your settings stay.
- **Up to 3 apps** of your own on a device at once.
- **Before a demo**, reinstall that day or the day before, so it can't expire mid-presentation.

## Showing the app on a video call

To show Food Friend live on a Zoom call from the iPhone:

1. Install the **Zoom** app on the iPhone and join the meeting from it.
2. Tap **Share** → **Screen** → **Start Broadcast**.
3. Switch to Food Friend. Everyone sees your phone's screen.
4. To let them hear the voice, make sure the phone isn't muted, and turn on **Share Audio** if Zoom offers it.

Practice once before the real call. A quiet room and good light make recognition work best.

## What publishing on the App Store involves

If you want anyone to download your app:

1. **Join the Apple Developer Program** ($99 per year; organizations need extra paperwork).
2. **Prepare the listing:** app name, description, screenshots, an icon, an age rating, and a **privacy policy** describing what data the app collects. (Food Friend collects none.)
3. **Archive and upload** the app from Xcode (Product → Archive).
4. **App Review:** Apple checks every app against its guidelines, usually within a day or two. Apps for children have extra rules: no third-party ads or tracking, and careful handling of anything children share.
5. **Release** it, and keep it updated as new versions of iOS come out.

Other app stores (Google Play for Android) work in a similar way, with their own fees and reviews.

## What you've built

You've now gone through the whole process of making an app: planning for real users, setting up the tools, building screens, using the camera, adding on-device machine learning, using open data responsibly, testing with numbers, and getting the app onto a phone. Every app you use was made with these same steps.

## Ideas for your next app

- Add Spanish explanations and a Spanish voice.
- Train your own image classifier in Apple's **Create ML** app (it comes with Xcode) so it can recognize foods Vision doesn't know, such as yogurt.
- Make a "food explorer" that groups foods by color or by where they grow.
