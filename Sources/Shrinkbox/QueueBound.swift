import Foundation

/// Hands AVFoundation readers, writers and their inputs to the serial queue that drives them.
///
/// These classes are not `Sendable`, but the media-pump pattern Apple documents (`requestMediaDataWhenReady(on:)`) uses
/// each of them from one serial queue only, after the setup on the calling task is over. The value must never be touched
/// from anywhere else while the queue works on it: that is the contract this wrapper states, in one place, instead of
/// repeating it at every capture.
struct QueueBound<Value>: @unchecked Sendable {
    let value: Value
    init(_ value: Value) { self.value = value }
}
