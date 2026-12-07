import SwiftUI

// MARK: - Handleiding

struct GuideView: View {
    @State private var selected = DemoMode.guide ?? "hoist"
    private let guides = ["hoist", "halfmast", "order"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(L("guide.intro")).font(.subheadline).foregroundStyle(Theme.muted)

                    Picker(L("guide.picker"), selection: $selected.animation(.snappy)) {
                        ForEach(guides, id: \.self) { Text(L("guide.\($0).tab")).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .sensoryFeedback(.selection, trigger: selected)

                    HStack {
                        Text(L("guide.\(selected).title")).font(Theme.display(26)).foregroundStyle(Theme.ink)
                        Spacer()
                        FlagGlyph(halfMast: selected == "halfmast", size: 56)
                    }
                    .padding(.top, 4)

                    ForEach(1...4, id: \.self) { step in
                        HStack(alignment: .top, spacing: 14) {
                            Text(verbatim: String(format: "%02d", step))
                                .font(Theme.display(20, weight: .bold))
                                .foregroundStyle(Theme.accent)
                                .frame(width: 34, alignment: .leading)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(L("guide.\(selected).\(step).title")).font(.headline).foregroundStyle(Theme.ink)
                                Text(L("guide.\(selected).\(step).body")).font(.subheadline).foregroundStyle(Theme.muted)
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
                .padding(16)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle(L("tab.guide"))
        }
    }
}

// MARK: - FAQ

struct FAQView: View {
    @State private var expanded: Set<Int> = []
    static let count = 9

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(L("faq.intro")).font(.subheadline).foregroundStyle(Theme.muted).padding(.bottom, 6)
                    ForEach(1...Self.count, id: \.self) { i in
                        DisclosureGroup(isExpanded: Binding(
                            get: { expanded.contains(i) },
                            set: { open in withAnimation(.snappy) { if open { expanded.insert(i) } else { expanded.remove(i) } } }
                        )) {
                            Text(L("faq.\(i).a"))
                                .font(.subheadline).foregroundStyle(Theme.muted)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 8)
                        } label: {
                            Text(L("faq.\(i).q")).font(.body.weight(.semibold)).foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.leading)
                        }
                        .padding(16)
                        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
                .padding(16)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle(L("tab.faq"))
        }
    }
}
