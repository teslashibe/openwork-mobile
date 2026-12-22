nonisolated extension WhatsNewShipped {
  static let openworkComputers: WhatsNewEntry = .feature(
    id: "openwork-computers", day: "2026-12-22", title: "Pair Another Computer",
    symbol: "laptopcomputer", tint: .gray,
    summary: "Tap the computer’s name in the drawer and choose Manage Servers to pair another OpenWork or OpenCode computer.",
    details: [
      "Give each computer a name in Settings. Tap its name in the drawer to switch.",
      "Each computer keeps its own sessions, sign-in and server version.",
    ],
    example: "Switch between your laptop and desktop", tryIt: .servers
  )
}
