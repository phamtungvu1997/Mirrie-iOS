import SwiftData
import SwiftUI

/// "My Vanity" (active products + conflict tags) and ReciMe-style "To Buy / Restock" list.
struct VanityView: View {
    enum Segment: String, CaseIterable, Identifiable {
        case vanity = "My Vanity"
        case toBuy = "To Buy / Restock"
        var id: String { rawValue }
    }

    @Environment(\.modelContext) private var context
    @Query(sort: \VanityProductRecord.addedAt, order: .reverse) private var products: [VanityProductRecord]
    @Query(sort: \ShoppingItemRecord.createdAt) private var items: [ShoppingItemRecord]
    @State private var segment: Segment = .vanity
    @State private var newItem = ""

    private var groupedItems: [(String, [ShoppingItemRecord])] {
        let groups = Dictionary(grouping: items) { $0.routineTitle.isEmpty ? "My list" : $0.routineTitle }
        return groups.keys.sorted().map { ($0, groups[$0] ?? []) }
    }

    private var exportText: String {
        var lines = ["Mirrie Restock List ✨", ""]
        for (routine, routineItems) in groupedItems {
            lines.append(routine.uppercased())
            for item in routineItems {
                lines.append("\(item.isChecked ? "☑︎" : "☐") \(item.name)\(item.isRestock ? " (restock)" : "")")
            }
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Picker("Section", selection: $segment) {
                    ForEach(Segment.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)

                switch segment {
                case .vanity: vanityList
                case .toBuy: shoppingList
                }
            }
            .padding(.top, 8)
            .background(MirrieTheme.background.ignoresSafeArea())
        .accessibilityIdentifier("screen.vanity")
            .navigationTitle("Vanity")
            .toolbar {
                if segment == .toBuy {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: exportText) {
                            Label("Export", systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var vanityList: some View {
        if products.isEmpty {
            emptyState(symbol: "cabinet", title: "Your vanity is empty", subtitle: "Scan your shelf or import a routine to fill it.")
        } else {
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(products) { product in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: product.kind.symbol)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(product.category.tint)
                                .frame(width: 44, height: 44)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(product.category.tint.opacity(0.14)))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(product.name)
                                    .font(.mirrie(16, weight: .heavy))
                                    .foregroundStyle(MirrieTheme.ink)
                                Text("\(product.kind.title) · \(product.routineTitle)")
                                    .font(.mirrie(12, weight: .semibold))
                                    .foregroundStyle(MirrieTheme.inkSecondary)
                                    .lineLimit(1)
                                if !product.conflictTags.isEmpty {
                                    ForEach(product.conflictTags, id: \.self) { tag in
                                        Label(tag, systemImage: "exclamationmark.triangle.fill")
                                            .font(.mirrie(11, weight: .heavy))
                                            .foregroundStyle(MirrieTheme.danger)
                                            .padding(.horizontal, 8).padding(.vertical, 3)
                                            .background(Capsule().fill(MirrieTheme.danger.opacity(0.1)))
                                    }
                                } else {
                                    Label("No clashes", systemImage: "checkmark.seal.fill")
                                        .font(.mirrie(11, weight: .heavy))
                                        .foregroundStyle(MirrieTheme.actives)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        .mirrieCard(padding: 12, corner: 18)
                        .contextMenu {
                            Button("Remove from vanity", systemImage: "trash", role: .destructive) {
                                context.delete(product)
                                try? context.save()
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
    }

    @ViewBuilder
    private var shoppingList: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                TextField("Add a product to buy…", text: $newItem)
                    .font(.mirrie(15, weight: .medium))
                    .submitLabel(.done)
                    .onSubmit { addItem() }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(MirrieTheme.surface))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(MirrieTheme.border, lineWidth: MirrieTheme.borderWidth))
                Button {
                    addItem()
                } label: {
                    Image(systemName: "plus").font(.system(size: 18, weight: .heavy))
                }
                .buttonStyle(Tactile3DButtonStyle(fill: MirrieTheme.hydration, sound: .select, fullWidth: false, verticalPadding: 12))
                .disabled(newItem.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal, 20)

            if items.isEmpty {
                emptyState(symbol: "cart", title: "Nothing to buy", subtitle: "Imported routines add their products here automatically.")
            } else {
                List {
                    ForEach(groupedItems, id: \.0) { routine, routineItems in
                        Section(routine) {
                            ForEach(routineItems) { item in
                                Button {
                                    SoundAndHapticsEngine.shared.tap(.select)
                                    withAnimation(.snappy) { item.isChecked.toggle() }
                                    try? context.save()
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                                            .font(.system(size: 22, weight: .bold))
                                            .foregroundStyle(item.isChecked ? MirrieTheme.actives : MirrieTheme.borderStrong)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.name)
                                                .font(.mirrie(15, weight: .bold))
                                                .strikethrough(item.isChecked)
                                                .foregroundStyle(item.isChecked ? MirrieTheme.inkSecondary : MirrieTheme.ink)
                                            if !item.note.isEmpty {
                                                Text(item.note)
                                                    .font(.mirrie(12, weight: .medium))
                                                    .foregroundStyle(MirrieTheme.inkSecondary)
                                            }
                                        }
                                        Spacer()
                                        if item.isRestock {
                                            Text("RESTOCK")
                                                .font(.mirrie(10, weight: .black))
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 7).padding(.vertical, 3)
                                                .background(Capsule().fill(MirrieTheme.flame))
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                            .onDelete { offsets in
                                for offset in offsets { context.delete(routineItems[offset]) }
                                try? context.save()
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
    }

    private func addItem() {
        let name = newItem.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        context.insert(ShoppingItemRecord(name: name, routineTitle: "My list", note: "Added manually"))
        try? context.save()
        newItem = ""
        SoundAndHapticsEngine.shared.tap(.pop)
    }

    private func emptyState(symbol: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 10) {
            Spacer()
            Image(systemName: symbol).font(.system(size: 44, weight: .bold)).foregroundStyle(MirrieTheme.borderStrong)
            Text(title).font(.mirrie(19, weight: .heavy)).foregroundStyle(MirrieTheme.ink)
            Text(subtitle).font(.mirrie(14, weight: .medium)).foregroundStyle(MirrieTheme.inkSecondary).multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.horizontal, 40)
        .frame(maxWidth: .infinity)
    }
}
