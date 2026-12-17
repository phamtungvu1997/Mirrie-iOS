import Combine
import SwiftData
import SwiftUI
import UIKit

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppRouter.self) private var router
    @Environment(StoreKitManager.self) private var store
    @Environment(GrowthFunnelTracker.self) private var growth
    @Query(sort: \RoutineRecord.createdAt) private var routines: [RoutineRecord]
    @Query private var profiles: [UserProfileRecord]
    @Query(sort: \StreakLogRecord.day) private var logs: [StreakLogRecord]

    @State private var selectedDay = Date()
    @State private var showHeatmap = false
    @State private var fabOpen = false
    @State private var playing: RoutineRecord?
    @State private var pendingImports: [PendingImport] = []
    @State private var clipboardHasURL = false

    private var profile: UserProfileRecord? { profiles.first }
    private var activeRoutines: [RoutineRecord] {
        routines.filter(\.isActive).sorted { lhs, rhs in
            lhs.category.sortOrder == rhs.category.sortOrder ? lhs.createdAt < rhs.createdAt : lhs.category.sortOrder < rhs.category.sortOrder
        }
    }
    private var dailyRings: BeautyRings { RingScoreCalculator.average(activeRoutines.map(\.rings)) }
    private var dailyScore: Int { activeRoutines.isEmpty ? 0 : RingScoreCalculator.harmonyScore(for: dailyRings) }
    private var completedDays: Set<Date> {
        Set(logs.filter { $0.kind != .bonus }.map { Calendar.current.startOfDay(for: $0.day) })
    }
    private var frozenDays: Set<Date> {
        Set(logs.filter { $0.kind == .frozen }.map { Calendar.current.startOfDay(for: $0.day) })
    }
    private var openClashes: Int { activeRoutines.reduce(0) { $0 + $1.conflictIDs.count } }

    var body: some View {
        @Bindable var router = router
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HomeHeader(
                        streak: profile?.currentStreak ?? 0,
                        shields: profile?.freezeShields ?? 0,
                        onTap: { showHeatmap = true }
                    )
                    WeekStrip(selected: $selectedDay, completedDays: completedDays, frozenDays: frozenDays)
                    BeautyRingsCard(
                        score: dailyScore,
                        rings: dailyRings,
                        subtitle: activeRoutines.isEmpty ? "Scan or import a routine to light up your rings." : "\(activeRoutines.count) routines · \(openClashes == 0 ? "no clashes" : "\(openClashes) clash\(openClashes == 1 ? "" : "es") to fix")"
                    )
                    importToast
                    todaySection
                    DailyChestCard(profile: profile)
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)
                .padding(.bottom, 130)
            }
            .scrollIndicators(.hidden)

            if fabOpen {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
                    .onTapGesture { withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { fabOpen = false } }
                    .transition(.opacity)
            }

            FloatingActionMenu(isOpen: $fabOpen) { action in
                fabOpen = false
                switch action {
                case .scan: router.requestScanner(isPro: store.isPro || (profile?.isPro == true), growth: growth)
                case .importLink: router.openImporter(prefill: nil)
                case .demo: router.isDemoPickerPresented = true
                }
            }
            .padding(.trailing, 20)
            .padding(.bottom, 18)
        }
        .background(MirrieTheme.background.ignoresSafeArea())
        .accessibilityIdentifier("screen.dashboard")
        .sheet(isPresented: $showHeatmap) {
            StreakHeatmapSheet()
                .presentationDetents([.large])
        }
        .sheet(isPresented: $router.isImporterPresented) {
            ImportLinkView(prefill: router.importPrefill) { routine, startNow in
                router.isImporterPresented = false
                startLater(routine, startNow)
            }
        }
        .fullScreenCover(isPresented: $router.isScannerPresented) {
            ScannerView { routine, startNow in
                router.isScannerPresented = false
                startLater(routine, startNow)
            }
        }
        .sheet(isPresented: $router.isDemoPickerPresented) {
            DemoPickerView { routine, startNow in
                router.isDemoPickerPresented = false
                startLater(routine, startNow)
            }
        }
        .fullScreenCover(item: $playing) { routine in
            RoutinePlayerView(routine: routine)
        }
        .onChange(of: router.playNextRequested) { _, requested in
            guard requested else { return }
            router.playNextRequested = false
            playing = activeRoutines.first { !$0.isCompleted(on: Date()) } ?? activeRoutines.first
        }
        .task {
            refreshImportSignals()
            if router.playNextRequested {
                router.playNextRequested = false
                playing = activeRoutines.first { !$0.isCompleted(on: Date()) } ?? activeRoutines.first
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            refreshImportSignals()
        }
    }

    private func startLater(_ routine: RoutineRecord?, _ startNow: Bool) {
        guard let routine, startNow else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(650))
            playing = routine
        }
    }

    private func refreshImportSignals() {
        pendingImports = SharedAppGroupStore.pendingImports()
        clipboardHasURL = !LaunchConfiguration.isUIVerifyDashboard && UIPasteboard.general.hasURLs
    }

    @ViewBuilder
    private var importToast: some View {
        if let item = pendingImports.last {
            ImportToast(
                symbol: item.urlString.flatMap { URL(string: $0) }.map { SocialPlatform.detect($0).symbol } ?? "square.and.arrow.down.fill",
                title: "Routine ready to import",
                subtitle: item.urlString ?? String(item.text.prefix(60)),
                action: {
                    SharedAppGroupStore.removePending(id: item.id)
                    pendingImports.removeAll { $0.id == item.id }
                    router.openImporter(prefill: item.importText)
                }
            )
        } else if clipboardHasURL {
            ImportToast(
                symbol: "doc.on.clipboard.fill",
                title: "Copied a TikTok or Reel link?",
                subtitle: "Tap to turn it into a routine",
                action: {
                    let pasted = UIPasteboard.general.url?.absoluteString ?? UIPasteboard.general.string
                    clipboardHasURL = false
                    router.openImporter(prefill: pasted)
                }
            )
        }
    }

    @ViewBuilder
    private var todaySection: some View {
        HStack {
            Text("Today's routines")
                .font(.mirrie(20, weight: .heavy))
                .foregroundStyle(MirrieTheme.ink)
            Spacer()
            Text(selectedDay.formatted(.dateTime.weekday(.wide)))
                .font(.mirrie(14, weight: .bold))
                .foregroundStyle(MirrieTheme.inkSecondary)
        }
        if activeRoutines.isEmpty {
            VStack(spacing: 12) {
                MirrieMascotView(mood: .idle, size: 70).frame(height: 90)
                Text("No routines yet").font(.mirrie(18, weight: .heavy))
                Text("Tap + to scan your shelf, paste a TikTok link or try a viral demo.")
                    .font(.mirrie(14, weight: .medium))
                    .foregroundStyle(MirrieTheme.inkSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .mirrieCard()
        } else {
            ForEach(activeRoutines) { routine in
                RoutineCard(routine: routine, isDone: routine.isCompleted(on: selectedDay)) {
                    playing = routine
                }
            }
        }
    }
}
