//
//  BookingsView.swift
//  TripTailor
//
//  Created by Claude on 2025-11-10.
//

import SwiftUI

struct BookingsView: View {
    let trip: Trip

    @StateObject private var viewModel = BookingViewModel()
    @State private var selectedTab = 0

    var body: some View {
        VStack {
            Picker("", selection: $selectedTab) {
                Text("hotel_bookings".localized).tag(0)
                Text("flight_bookings".localized).tag(1)
            }
            .pickerStyle(.segmented)
            .padding()

            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                TabView(selection: $selectedTab) {
                    HotelBookingsTab(trip: trip, viewModel: viewModel)
                        .tag(0)

                    FlightBookingsTab(trip: trip, viewModel: viewModel)
                        .tag(1)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        .navigationTitle("bookings".localized)
        .task {
            if let tripId = trip.id {
                await viewModel.loadBookings(for: tripId)
            }
        }
        .languageAware()
    }
}

struct HotelBookingsTab: View {
    let trip: Trip
    @ObservedObject var viewModel: BookingViewModel
    @State private var showingAddBooking = false

    var body: some View {
        List {
            if viewModel.hotelBookings.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "bed.double")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    Text("no_bookings".localized)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            } else {
                ForEach(viewModel.hotelBookings) { booking in
                    HotelBookingRow(booking: booking)
                }
                .onDelete { indexSet in
                    Task {
                        for index in indexSet {
                            await viewModel.deleteHotelBooking(viewModel.hotelBookings[index])
                        }
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddBooking = true }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddBooking) {
            Text("Hotel Booking Search - Coming Soon")
                .navigationTitle("search_hotels".localized)
        }
    }
}

struct FlightBookingsTab: View {
    let trip: Trip
    @ObservedObject var viewModel: BookingViewModel
    @State private var showingAddBooking = false

    var body: some View {
        List {
            if viewModel.flightBookings.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "airplane")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    Text("no_bookings".localized)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            } else {
                ForEach(viewModel.flightBookings) { booking in
                    FlightBookingRow(booking: booking)
                }
                .onDelete { indexSet in
                    Task {
                        for index in indexSet {
                            await viewModel.deleteFlightBooking(viewModel.flightBookings[index])
                        }
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddBooking = true }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddBooking) {
            Text("Flight Booking Search - Coming Soon")
                .navigationTitle("search_flights".localized)
        }
    }
}

struct HotelBookingRow: View {
    let booking: HotelBooking

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "bed.double.fill")
                    .foregroundColor(.blue)
                Text(booking.hotelName)
                    .font(.headline)
            }

            Text(booking.hotelAddress)
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack {
                Label(booking.checkInDate.formatted(date: .abbreviated, time: .omitted), systemImage: "arrow.right.circle")
                Text("-")
                Label(booking.checkOutDate.formatted(date: .abbreviated, time: .omitted), systemImage: "arrow.left.circle")
            }
            .font(.caption)

            HStack {
                Text("\(booking.numberOfNights) nights • \(booking.numberOfGuests) guests • \(booking.numberOfRooms) rooms")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                Text("\(booking.currency) \(booking.totalPrice, specifier: "%.2f")")
                    .font(.headline)
                    .foregroundColor(.green)
            }

            if let confirmation = booking.confirmationNumber {
                Text("Confirmation: \(confirmation)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct FlightBookingRow: View {
    let booking: FlightBooking

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "airplane")
                    .foregroundColor(.blue)
                Text("\(booking.airline) \(booking.flightNumber)")
                    .font(.headline)
            }

            HStack {
                VStack(alignment: .leading) {
                    Text(booking.departureAirport.code)
                        .font(.title3)
                        .fontWeight(.bold)
                    Text(booking.departureTime.formatted(date: .omitted, time: .shortened))
                        .font(.caption)
                }

                Spacer()

                VStack {
                    Image(systemName: "arrow.right")
                    Text("\(booking.duration / 60)h \(booking.duration % 60)m")
                        .font(.caption2)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text(booking.arrivalAirport.code)
                        .font(.title3)
                        .fontWeight(.bold)
                    Text(booking.arrivalTime.formatted(date: .omitted, time: .shortened))
                        .font(.caption)
                }
            }

            HStack {
                Text("\(booking.passengers.count) passengers • \(booking.cabin.displayName)")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                Text("\(booking.currency) \(booking.price, specifier: "%.2f")")
                    .font(.headline)
                    .foregroundColor(.green)
            }

            if let pnr = booking.pnr {
                Text("PNR: \(pnr)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
