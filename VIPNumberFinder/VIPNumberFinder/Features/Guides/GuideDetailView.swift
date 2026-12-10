import SwiftUI

struct GuideDetailView: View {
    let guide: Guide

    var body: some View {
        ZStack {
            VNFBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VNFCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Image(systemName: guide.symbol)
                                .font(.system(size: 30, weight: .semibold))
                                .foregroundStyle(VNFTheme.cyan)
                            Text(guide.title)
                                .font(VNFTheme.title(26))
                                .foregroundStyle(VNFTheme.textPrimary)
                            Text(guide.summary)
                                .font(VNFTheme.body(14))
                                .foregroundStyle(VNFTheme.textSecondary)
                        }
                    }
                    ForEach(guide.sections, id: \.self) { section in
                        VNFCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(section.heading)
                                    .font(VNFTheme.heading(17))
                                    .foregroundStyle(VNFTheme.textPrimary)
                                ForEach(section.bullets, id: \.self) { bullet in
                                    HStack(alignment: .top, spacing: 8) {
                                        Circle()
                                            .fill(VNFTheme.cyan)
                                            .frame(width: 5, height: 5)
                                            .padding(.top, 6)
                                        Text(bullet)
                                            .font(VNFTheme.body(13))
                                            .foregroundStyle(VNFTheme.textSecondary)
                                    }
                                }
                            }
                        }
                    }
                    if !guide.links.isEmpty {
                        VNFCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Official links")
                                    .font(VNFTheme.heading(17))
                                    .foregroundStyle(VNFTheme.textPrimary)
                                ForEach(guide.links, id: \.self) { link in
                                    Link(destination: link.url) {
                                        HStack {
                                            Text(link.title)
                                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                                .foregroundStyle(VNFTheme.cyan)
                                            Spacer()
                                            Image(systemName: "arrow.up.right")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundStyle(VNFTheme.cyan)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Text("Guides are general information, not financial or legal advice. Provider terms always apply.")
                        .font(.system(size: 11))
                        .foregroundStyle(VNFTheme.textMuted)
                }
                .padding(16)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Guide")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(VNFTheme.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}
