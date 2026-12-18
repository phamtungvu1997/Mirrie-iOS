import CoreImage.CIFilterBuiltins
import SwiftUI

/// Zero-backend shareable routine deep-link & QR code card (mirrie://share?payload=...).
struct RoutineShareSheet: View {
    @Environment(\.dismiss) private var dismiss
    let routine: RoutineRecord

    @State private var copied = false

    private var payload: SharedRoutinePayload {
        SharedRoutinePayload(
            title: routine.title,
            categoryRaw: routine.category.rawValue,
            creator: "@mirrie.glow",
            steps: routine.orderedSteps.map {
                SharedRoutinePayload.Step(
                    title: $0.title,
                    dosage: $0.detail,
                    waitSeconds: $0.waitSeconds
                )
            }
        )
    }

    private var shareURL: URL? {
        RoutineShareCodec.encodeShareURL(payload)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(spacing: 14) {
                    Text(routine.title)
                        .font(.system(.title3, design: .rounded).weight(.heavy))
                        .foregroundStyle(MirrieTheme.ink)
                        .multilineTextAlignment(.center)

                    Text("\(routine.orderedSteps.count) Steps • Harmony \(routine.harmonyScore)% • Zero-Backend Link")
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundStyle(MirrieTheme.inkSecondary)

                    if let shareURL, let qrImage = generateQRCode(from: shareURL.absoluteString) {
                        Image(uiImage: qrImage)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .padding(16)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                            .shadow(color: .black.opacity(0.06), radius: 14, y: 6)
                    }

                    Text("Scan or tap link to open this exact routine inside Mirrie.")
                        .font(.system(.caption, design: .default).weight(.medium))
                        .foregroundStyle(MirrieTheme.inkSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(MirrieTheme.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(MirrieTheme.coolPearl, lineWidth: 1.5)
                )

                if let shareURL {
                    ShareLink(
                        item: shareURL,
                        subject: Text("Try my \(routine.title) in Mirrie"),
                        message: Text("Tap to import my \(routine.orderedSteps.count)-step routine directly into Mirrie:")
                    ) {
                        Label("Share Routine Link", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(Tactile3DButtonStyle(variant: .sorbetRose, cornerRadius: 20, minHeight: 54))

                    Button {
                        UIPasteboard.general.string = shareURL.absoluteString
                        copied = true
                        SoundAndHapticsEngine.shared.tap()
                    } label: {
                        Label(copied ? "Copied mirrie:// Link!" : "Copy Deep Link", systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(Tactile3DButtonStyle(variant: .secondary, cornerRadius: 20, minHeight: 50))
                }

                Spacer()
            }
            .padding(20)
            .background(MirrieTheme.porcelain.ignoresSafeArea())
            .navigationTitle("Share Routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                }
            }
        }
    }

    private func generateQRCode(from string: String) -> UIImage? {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"
        guard let outputImage = filter.outputImage else { return nil }
        let scaled = outputImage.transformed(by: CGAffineTransform(scaleX: 8, y: 8))
        guard let cgImage = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
