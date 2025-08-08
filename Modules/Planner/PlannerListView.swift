import SwiftUI
import Combine

struct PlannerListView: View {
    @EnvironmentObject var env: AppEnvironment
    @State private var plans: [Plan] = []
    @State private var cancellable: AnyCancellable?

    var body: some View {
        List(plans) { plan in
            VStack(alignment: .leading) {
                Text(plan.title).bold()
                Text(env.dateService.timeAgo(from: plan.startAt)).font(.caption).foregroundStyle(.secondary)
            }
        }
        .onAppear {
            cancellable = env.plansService.observePlans().receive(on: DispatchQueue.main).sink { plans in
                self.plans = plans
            }
        }
        .onDisappear { cancellable?.cancel() }
        .navigationTitle("Planner")
    }
}