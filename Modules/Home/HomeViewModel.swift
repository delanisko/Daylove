import Foundation
import Combine

final class HomeViewModel: ObservableObject {
    @Published var myMood: MoodType? = nil
    @Published var partnerMood: MoodType? = nil

    private let moodService: MoodService
    private let kissService: KissService
    private var cancellables = Set<AnyCancellable>()

    init(moodService: MoodService, kissService: KissService) {
        self.moodService = moodService
        self.kissService = kissService

        moodService.myMood
            .receive(on: DispatchQueue.main)
            .assign(to: &self.$myMood)

        moodService.partnerMood
            .receive(on: DispatchQueue.main)
            .assign(to: &self.$partnerMood)
    }

    func setMood(_ mood: MoodType) {
        Task { try? await moodService.setMood(mood) }
    }

    func sendKiss() {
        Task { try? await kissService.sendKiss() }
    }
}