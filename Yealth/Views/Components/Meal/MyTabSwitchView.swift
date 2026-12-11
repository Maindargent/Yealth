import SwiftUI

struct MealTabSwitchView: View {
    @Binding var selectedTab: MealTabSelection

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MealTabSelection.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.snappy) {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(selectedTab == tab ? .white : Color.blueDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            Capsule()
                                .fill(selectedTab == tab ? Color.blueDark : Color.clear)
                        )
                }
            }
        }
        .padding(4)
        .background(
            Capsule()
                .fill(Color.blueLight.opacity(0.25))
                .overlay(Capsule().stroke(Color.blueLight, lineWidth: 1))
        )
        .padding(.horizontal, 28)
    }
}
