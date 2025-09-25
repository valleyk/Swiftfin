//
// Swiftfin is subject to the terms of the Mozilla Public
// License, v2.0. If a copy of the MPL was not distributed with this
// file, you can obtain one at https://mozilla.org/MPL/2.0/.
//
// Copyright (c) 2025 Jellyfin & Jellyfin Contributors
//

import Factory
import JellyfinAPI
import SwiftUI

struct DownloadListView: View {

    @ObservedObject
    var viewModel: DownloadListViewModel

    init(viewModel: DownloadListViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        List {
            ForEach(viewModel.items) { item in
                DownloadTaskRow(downloadTask: item)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            viewModel.deleteItem(item)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
        .listStyle(PlainListStyle())
        .navigationTitle(L10n.downloads)
        .navigationBarTitleDisplayMode(.inline)
        .refreshable {
            self.viewModel.reload()
        }
        .onAppear(perform: {
            viewModel.reload()
        })
    }
}

extension DownloadListView {

    struct DownloadTaskRow: View {

        @EnvironmentObject
        private var router: DownloadListCoordinator.Router

        let downloadTask: DownloadTask

        private var progressPercentage: Double {
            guard let totalTicks = downloadTask.item.runTimeTicks,
                  let playedTicks = downloadTask.item.userData?.playbackPositionTicks,
                  totalTicks > 0
            else {
                return 0
            }
            return Double(playedTicks) / Double(totalTicks)
        }

        var body: some View {
            Button {
                router.route(to: \.downloadTask, downloadTask)
            } label: {
                ZStack(alignment: .leading) {
                    // Progress bar background
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))

                    // Progress bar
                    Rectangle()
                        .fill(Color.blue.opacity(0.5))
                        .frame(width: UIScreen.main.bounds.width * CGFloat(progressPercentage))

                    // Content
                    HStack(alignment: .bottom) {
                        ImageView(downloadTask.getImageURL(name: "Primary"))
                            .failure {
                                Color.secondary
                                    .opacity(0.8)
                            }.frame(maxWidth: 100, maxHeight: 100)
                            .posterShadow()

                        VStack(alignment: .leading) {
                            Text(downloadTask.item.displayTitleLocal)
                                .foregroundColor(.primary)
                                .fontWeight(.semibold)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)

                            Text("\(Int(progressPercentage * 100))% watched")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical)

                        Spacer()
                    }
                    .padding(.horizontal)
                }
            }
            .frame(height: 100) // Adjust this value as needed
            .onAppear {
                print("DownloadTaskRow appeared for item: \(downloadTask.item.displayTitleLocal)")
            }
        }
    }
}
