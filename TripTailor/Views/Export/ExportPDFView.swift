import SwiftUI
import PDFKit

struct ExportPDFView: View {
    @Environment(\.dismiss) var dismiss
    let trip: Trip

    @State private var isGenerating = false
    @State private var pdfURL: URL?

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if isGenerating {
                    VStack(spacing: 15) {
                        ProgressView()
                            .scaleEffect(1.5)

                        Text("Generating PDF...")
                            .font(.headline)
                    }
                } else if let url = pdfURL {
                    VStack(spacing: 20) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)

                        Text("PDF Ready!")
                            .font(.title2)
                            .fontWeight(.bold)

                        Button(action: {
                            sharePDF(url: url)
                        }) {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share PDF")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        .padding(.horizontal)

                        Button(action: {
                            savePDF(url: url)
                        }) {
                            HStack {
                                Image(systemName: "arrow.down.doc")
                                Text("Save to Files")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.systemGray6))
                            .foregroundColor(.blue)
                            .cornerRadius(10)
                        }
                        .padding(.horizontal)
                    }
                } else {
                    VStack(spacing: 20) {
                        Image(systemName: "doc.text")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)

                        Text("Export Itinerary")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Generate a PDF version of your trip itinerary for offline access")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        Button(action: {
                            generatePDF()
                        }) {
                            HStack {
                                Image(systemName: "doc.text.fill")
                                Text("Generate PDF")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .navigationTitle("Export PDF")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func generatePDF() {
        isGenerating = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            let renderer = PDFRenderer(trip: trip)
            pdfURL = renderer.generatePDF()
            isGenerating = false
        }
    }

    private func sharePDF(url: URL) {
        let activityVC = UIActivityViewController(
            activityItems: [url],
            applicationActivities: nil
        )

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }

    private func savePDF(url: URL) {
        let documentPicker = UIDocumentPickerViewController(forExporting: [url])

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(documentPicker, animated: true)
        }
    }
}

class PDFRenderer {
    let trip: Trip

    init(trip: Trip) {
        self.trip = trip
    }

    func generatePDF() -> URL {
        let pdfMetaData = [
            kCGPDFContextCreator: "TripTailor",
            kCGPDFContextTitle: trip.name
        ]

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8) // A4 size
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        let data = renderer.pdfData { context in
            context.beginPage()

            // Title
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24),
                .foregroundColor: UIColor.black
            ]
            let title = trip.name as NSString
            title.draw(at: CGPoint(x: 50, y: 50), withAttributes: titleAttributes)

            // Trip Details
            var yOffset: CGFloat = 100
            let detailAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: UIColor.darkGray
            ]

            let cities = trip.cities.map { "\($0.name), \($0.country)" }.joined(separator: ", ")
            (cities as NSString).draw(at: CGPoint(x: 50, y: yOffset), withAttributes: detailAttributes)
            yOffset += 30

            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium
            let dateRange = "\(dateFormatter.string(from: trip.startDate)) - \(dateFormatter.string(from: trip.endDate))"
            (dateRange as NSString).draw(at: CGPoint(x: 50, y: yOffset), withAttributes: detailAttributes)
            yOffset += 50

            // Days
            let dayHeaderAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 18),
                .foregroundColor: UIColor.black
            ]

            let placeAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.black
            ]

            for day in trip.days {
                if yOffset > 750 {
                    context.beginPage()
                    yOffset = 50
                }

                let dayTitle = "Day \(day.dayNumber) - \(dateFormatter.string(from: day.date))"
                (dayTitle as NSString).draw(at: CGPoint(x: 50, y: yOffset), withAttributes: dayHeaderAttributes)
                yOffset += 30

                for place in day.places {
                    if yOffset > 750 {
                        context.beginPage()
                        yOffset = 50
                    }

                    let placeText = "• \(place.name)"
                    (placeText as NSString).draw(at: CGPoint(x: 70, y: yOffset), withAttributes: placeAttributes)
                    yOffset += 20

                    if let address = place.address {
                        let addressText = "  \(address)"
                        (addressText as NSString).draw(at: CGPoint(x: 90, y: yOffset), withAttributes: detailAttributes)
                        yOffset += 25
                    } else {
                        yOffset += 5
                    }
                }

                yOffset += 20
            }
        }

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(trip.name).pdf")
        try? data.write(to: url)
        return url
    }
}

struct ExportPDFView_Previews: PreviewProvider {
    static var previews: some View {
        ExportPDFView(trip: Trip(
            name: "Paris Adventure",
            cities: [City(name: "Paris", country: "France", latitude: 48.8566, longitude: 2.3522)],
            startDate: Date(),
            endDate: Date().addingTimeInterval(7 * 24 * 60 * 60),
            budget: 2000,
            currency: "USD",
            interests: ["Food"],
            days: [],
            participants: ["user1"],
            createdBy: "user1",
            createdAt: Date(),
            updatedAt: Date(),
            isMultiCity: false
        ))
    }
}
