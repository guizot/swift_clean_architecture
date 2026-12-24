import Foundation
import Testing

@testable import DesignSystem

@Suite("ToastMessage Model")
struct ToastMessageTests {
    @Test("Defaults to nil actionLabel and 3.5s auto-dismiss duration")
    func defaultValues() {
        let toast = ToastMessage(message: "Added octocat to favorites")

        #expect(toast.message == "Added octocat to favorites")
        #expect(toast.actionLabel == nil)
        #expect(toast.duration == .milliseconds(3500))
    }

    @Test("Preserves custom actionLabel and duration")
    func customActionAndDuration() {
        let id = UUID()
        let toast = ToastMessage(
            id: id,
            message: "Removed octocat from favorites",
            actionLabel: "Undo",
            duration: .seconds(5)
        )

        #expect(toast.id == id)
        #expect(toast.message == "Removed octocat from favorites")
        #expect(toast.actionLabel == "Undo")
        #expect(toast.duration == .seconds(5))
    }

    @Test("Generates distinct IDs and compares by value for Equatable")
    func identityAndEquality() {
        let sharedId = UUID()
        let first = ToastMessage(id: sharedId, message: "Saved", actionLabel: "Undo")
        let duplicate = ToastMessage(id: sharedId, message: "Saved", actionLabel: "Undo")
        let differentText = ToastMessage(id: sharedId, message: "Deleted", actionLabel: "Undo")
        let autoA = ToastMessage(message: "Saved")
        let autoB = ToastMessage(message: "Saved")

        #expect(first == duplicate)
        #expect(first != differentText)
        #expect(autoA.id != autoB.id)
        #expect(autoA != autoB)
    }
}
