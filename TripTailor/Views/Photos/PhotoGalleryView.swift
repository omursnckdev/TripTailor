//
//  PhotoGalleryView.swift
//  TripTailor
//
//  Created by Claude on 2025-11-10.
//

import SwiftUI
import PhotosUI

struct PhotoGalleryView: View {
    let trip: Trip

    @StateObject private var viewModel = PhotoViewModel()
    @State private var showingImagePicker = false
    @State private var selectedItem: PhotosPickerItem?
    @State private var showingPhotoDetail: Photo?

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        ScrollView {
            if viewModel.photos.isEmpty && !viewModel.isLoading {
                emptyState
            } else {
                photoGrid
            }
        }
        .navigationTitle("photos".localized)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Image(systemName: "plus")
                }
            }
        }
        .task {
            if let tripId = trip.id {
                await viewModel.loadPhotos(for: tripId)
            }
        }
        .onChange(of: selectedItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let tripId = trip.id {
                    await viewModel.uploadPhoto(
                        tripId: tripId,
                        imageData: data,
                        caption: nil,
                        dayNumber: nil,
                        placeId: nil
                    )
                }
            }
        }
        .sheet(item: $showingPhotoDetail) { photo in
            PhotoDetailView(photo: photo, viewModel: viewModel)
        }
        .languageAware()
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 64))
                .foregroundColor(.gray)

            Text("no_photos".localized)
                .font(.headline)
                .foregroundColor(.secondary)

            Text("add_photos".localized)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    private var photoGrid: some View {
        LazyVGrid(columns: columns, spacing: 2) {
            ForEach(viewModel.photos) { photo in
                Button(action: {
                    showingPhotoDetail = photo
                }) {
                    AsyncImage(url: URL(string: photo.url)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Color.gray.opacity(0.3)
                    }
                    .frame(height: 120)
                    .clipped()
                }
            }
        }
    }
}

struct PhotoDetailView: View {
    let photo: Photo
    @ObservedObject var viewModel: PhotoViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            VStack {
                AsyncImage(url: URL(string: photo.url)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    ProgressView()
                }

                if let caption = photo.caption {
                    Text(caption)
                        .padding()
                }

                HStack {
                    Button(action: {
                        Task {
                            await viewModel.likePhoto(photo)
                        }
                    }) {
                        HStack {
                            Image(systemName: photo.likes.isEmpty ? "heart" : "heart.fill")
                            Text("\(photo.likes.count)")
                        }
                    }
                    .padding()

                    Spacer()

                    Text(photo.createdAt, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding()
                }
            }
            .navigationTitle("photo_album".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("close".localized) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(role: .destructive) {
                        Task {
                            await viewModel.deletePhoto(photo)
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "trash")
                    }
                }
            }
            .languageAware()
        }
    }
}
