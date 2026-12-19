# Chapter 3: Using the camera

**What you'll do:** learn how Food Friend asks for the camera, shows the live picture, and takes a photo.
**Time:** about 45 minutes.
**By the end:** you can point your iPhone at a food, tap **What is it?**, and see the photo you took.

You need a real iPhone for this chapter, because the Simulator has no camera. Without one, you can still follow along and use the pretend photo.

## How the camera works in an app

Using the camera takes four pieces working together:

1. **Permission.** iOS asks the person "Allow Food Friend to use the camera?" An app can never use the camera without a yes.
2. **A capture session.** Think of it as a pipe: the camera goes in one end, and pictures come out the other.
3. **A preview.** A view that shows what the camera sees, live, on screen.
4. **A photo output.** The part of the pipe that takes a still photo when asked.

In the project these live in the `Camera` folder:

| File | Piece |
| --- | --- |
| `Camera/CameraModel.swift` | Permission, the capture session and taking photos |
| `Camera/CameraPreview.swift` | The live preview |
| `Views/CameraScreen.swift` | The screen the child sees: preview, aiming frame and the big button |
| `Camera/PretendPhoto.swift` | A stand-in photo for the Simulator |

## Step 1: Explain why you need the camera

iOS will only ask for camera permission if the app explains *why* it wants it. This explanation is a setting, not code.

1. Click the blue **FoodFriend** project icon at the top of the Navigator, select the **FoodFriend** target, and open the **Info** tab.
2. Find **Privacy - Camera Usage Description**. Its value is: *"Food Friend uses the camera to look at a food and tell you what it is. Photos stay on this phone."*

This is the sentence the person sees in the permission pop-up. Keep it short, honest and friendly.

> 📸 *Screenshot to add: the Info tab with Camera Usage Description highlighted.*

> **What just happened?** If an app tries to use the camera without this sentence, iOS closes the app immediately. Apple requires it to protect people's privacy.

## Step 2: Ask for permission

Open `Camera/CameraModel.swift` and find `hasPermission()`:

```swift
switch AVCaptureDevice.authorizationStatus(for: .video) {
case .authorized:
    return true
case .notDetermined:
    return await AVCaptureDevice.requestAccess(for: .video)
default:
    return false
}
```

- `authorizationStatus` checks whether the person has already answered.
- If they said yes before (`.authorized`), carry on.
- If they've never been asked (`.notDetermined`), `requestAccess` shows the pop-up and waits for their answer. `await` means "wait here until the answer comes back, without freezing the screen".
- Anything else means they said no, so the app shows a friendly screen with an **Open Settings** button instead.

## Step 3: Start the camera

In the same file, `start()` sets up the "pipe":

```swift
let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
let input = try AVCaptureDeviceInput(device: device)
session.addInput(input)          // camera goes in
session.addOutput(photoOutput)   // photos come out
session.startRunning()           // turn it on
```

(The real code has a few extra safety checks.) If no camera is found, for example in the Simulator, the status becomes `.unavailable` and the app offers the pretend photo.

> **What just happened?** Starting a camera is slow, so the real code does it on a separate *queue* (a background line of work). That way the screen stays smooth while the camera warms up.

## Step 4: Show the live picture

SwiftUI has no built-in camera view, so `Camera/CameraPreview.swift` borrows one from UIKit, Apple's older way of building screens. `UIViewRepresentable` is the adapter that lets an old UIKit view live inside a SwiftUI screen. You don't need to understand every line; just know that it shows whatever the session sees.

## Step 5: Take a photo

Open `Views/CameraScreen.swift` and find `captureButton`. When it's tapped:

```swift
if let image = await camera.capturePhoto() {
    onCapture(image)
}
```

`capturePhoto()` asks the photo output for one picture and waits for it. `onCapture` hands the photo to `RootView`, which switches to the photo screen. The button is turned off (`.disabled(isCapturing)`) while a photo is being taken, so a second tap can't take two at once. A gentle vibration (`.sensoryFeedback`) confirms the tap.

## Step 6: Try it on your iPhone

1. Plug in your iPhone, choose it in the device menu, and press **▶ Run**.
2. Tap **Let's look!**. iOS asks for camera permission. Tap **Allow**.
3. Point the camera at a piece of fruit inside the dashed frame and tap **What is it?**.
4. You'll see your photo. (In this chapter's version the app says "Great photo!"; from chapter 4 on, it tells you what the food is.) Tap **Find another food** to go back to the camera.

> 📸 *Screenshot to add: the camera screen with a tomato inside the aiming frame.*

## Accessibility check

Turn on **VoiceOver** (Settings → Accessibility → VoiceOver, or triple-click the side button if you've set up the shortcut). Swipe right to move between items. You should hear "What is it? Button. Takes a photo of the food." Every button in the app has a label like this so people who can't see the screen can still use it.

## Common problems

- **The app closes as soon as the camera screen opens.** The Camera Usage Description is missing (Step 1).
- **Black screen with a "Open Settings" message.** You tapped Don't Allow earlier. Tap Open Settings and switch Camera on.
- **"I can't find a camera".** You're running in the Simulator. Use a real iPhone, or tap Use a pretend photo.
- **The picture is frozen after coming back to the app.** Go back to the start screen and tap Let's look! again.

**Next:** [Chapter 4: Building friendly, accessible screens](04-friendly-accessible-screens.md)
