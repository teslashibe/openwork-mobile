import AVFoundation
import Testing
@testable import OpenCode

// Drive the delegate without playing audio or using a provider key.
@MainActor
@Suite(.serialized, .timeLimit(.minutes(1)))
struct VoicePreviewPlaybackTests {
  private func clip() throws -> (AVAudioPlayer, VoicePreviewPlayback) {
    let data = VoiceCallSoundBank.wavData(from: [Float](repeating: 0, count: 4_800))
    let player = try AVAudioPlayer(data: data)
    return (player, VoicePreviewPlayback(player: player))
  }

  @Test func successfulFinishDetachesDelegate() async throws {
    let (player, playback) = try clip()
    #expect(player.delegate === playback)
    playback.audioPlayerDidFinishPlaying(player, successfully: true)
    try await playback.waitForCompletion()
    #expect(player.delegate == nil)
  }

  @Test func unsuccessfulFinishAndDecodeErrorFailTheClip() async throws {
    for decodeError in [false, true] {
      let (player, playback) = try clip()
      if decodeError {
        playback.audioPlayerDecodeErrorDidOccur(player, error: nil)
      } else {
        playback.audioPlayerDidFinishPlaying(player, successfully: false)
      }
      await #expect(throws: VoicePreviewError.failed) { try await playback.waitForCompletion() }
      #expect(player.delegate == nil)
    }
  }

  @Test func stoppingBeforeTheWaitIgnoresLateCallbacksAndLeavesTheNextClipAlone() async throws {
    let (oldPlayer, old) = try clip()
    old.stop()
    let (player, next) = try clip()
    old.audioPlayerDecodeErrorDidOccur(oldPlayer, error: nil)
    old.stop()
    next.audioPlayerDidFinishPlaying(player, successfully: true)
    try await next.waitForCompletion()
    await #expect(throws: CancellationError.self) { try await old.waitForCompletion() }
    #expect(oldPlayer.delegate == nil)
  }

  @Test func cancellingBeforeTheWaitStartsStopsThatClip() async throws {
    let (player, playback) = try clip()
    let task = Task { try await playback.waitForCompletion() }
    task.cancel()
    await #expect(throws: CancellationError.self) { try await task.value }
    #expect(player.delegate == nil)
  }

  @Test func cancellingASuspendedWaitStopsThatClip() async throws {
    let (player, playback) = try clip()
    // Start on this actor and run up to the continuation's suspension point.
    let task = Task.immediate { @MainActor in try await playback.waitForCompletion() }
    task.cancel()
    await #expect(throws: CancellationError.self) { try await task.value }
    #expect(player.delegate == nil)
  }
}
