import AppKit
import Foundation

@MainActor
class FindMyPhonePlugin: PluginProtocol {
	let device: Device

	init(device: Device) { self.device = device }

	func canHandle(type: String) -> Bool { type == "kdeconnect.findmyphone.request" }

	func handle(packet: NetworkPacket) {
		KLog.log("[FindMyPhone] Request received from \(device.name) — playing alert sound")
		NSSound.beep()
		// Also flash the screen (subtle visual indicator)
		if let screen = NSScreen.main {
			let flash = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
			flash.backgroundColor = NSColor.white.withAlphaComponent(0.3)
			flash.level = .screenSaver
			flash.orderFront(nil)
			DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { flash.orderOut(nil) }
		}
	}

	/// The receiving device controls when the alert stops.
	func ringDevice() {
		let packet = NetworkPacket(type: "kdeconnect.findmyphone.request")
		device.send(packet)
		KLog.log("[FindMyPhone] Sent ring request to \(device.name)")
	}
}
