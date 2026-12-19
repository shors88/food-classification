@preconcurrency import AVFoundation
import Observation
import UIKit

/// Controls the iPhone camera: asks permission, starts the live view and takes photos.
@MainActor
@Observable
final class CameraModel: NSObject {
    enum Status: Equatable {
        case starting      // getting ready
        case running       // live view is on
        case denied        // the person said no to camera access
        case unavailable   // no camera, for example in the Simulator
    }

    private(set) var status: Status = .starting

    /// The capture session connects the camera (input) to the photo taker (output).
    let session = AVCaptureSession()

    private let photoOutput = AVCapturePhotoOutput()
    /// Camera work is slow, so it runs on its own queue to keep the screen smooth.
    private let sessionQueue = DispatchQueue(label: "FoodFriend.camera")
    private var isConfigured = false
    private var photoContinuation: CheckedContinuation<UIImage?, Never>?

    /// Asks for permission if needed, then turns the camera on.
    func start() async {
        guard await hasPermission() else {
            status = .denied
            return
        }
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else {
            status = .unavailable
            return
        }

        let session = self.session
        let photoOutput = self.photoOutput
        let needsSetup = !isConfigured
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            sessionQueue.async {
                if needsSetup {
                    session.beginConfiguration()
                    session.sessionPreset = .photo
                    if session.canAddInput(input) { session.addInput(input) }
                    if session.canAddOutput(photoOutput) { session.addOutput(photoOutput) }
                    session.commitConfiguration()
                }
                session.startRunning()
                continuation.resume()
            }
        }
        isConfigured = true
        status = .running
    }

    /// Turns the camera off to save battery when the camera screen closes.
    func stop() {
        let session = self.session
        sessionQueue.async {
            if session.isRunning { session.stopRunning() }
        }
    }

    /// Takes one photo and returns it, or nil if something went wrong.
    func capturePhoto() async -> UIImage? {
        guard status == .running, photoContinuation == nil else { return nil }
        return await withCheckedContinuation { continuation in
            photoContinuation = continuation
            photoOutput.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
        }
    }

    private func hasPermission() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        default:
            return false
        }
    }
}

extension CameraModel: AVCapturePhotoCaptureDelegate {
    /// iOS calls this when the photo is ready.
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput,
                                 didFinishProcessingPhoto photo: AVCapturePhoto,
                                 error: Error?) {
        let image = photo.fileDataRepresentation().flatMap { UIImage(data: $0) }
        Task { @MainActor in
            self.photoContinuation?.resume(returning: image)
            self.photoContinuation = nil
        }
    }
}
