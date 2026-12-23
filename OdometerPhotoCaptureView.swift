import SwiftUI
import UIKit

struct OdometerPhotoCaptureView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) private var dismiss

    @State private var capturedImage: UIImage?
    @State private var showCamera = false
    @State private var showPhotoLibrary = false
    @State private var date = Date()
    @State private var kmString = ""
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                if let img = capturedImage {
                    Section {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        Button("Anderes Foto aufnehmen") {
                            capturedImage = nil
                            openCamera()
                        }
                    }
                    Section("Kilometerstand") {
                        HStack {
                            TextField("Kilometerstand", text: $kmString)
                                .keyboardType(.numberPad)
                            Text("km").foregroundStyle(.secondary)
                        }
                        DatePicker("Datum", selection: $date, displayedComponents: .date)
                    }
                    Section("Notiz (optional)") {
                        TextField("z. B. Tankstelle, Werkstatt …", text: $note)
                    }
                } else {
                    Section {
                        VStack(spacing: 16) {
                            Image(systemName: "gauge.with.needle")
                                .font(.system(size: 44))
                                .foregroundStyle(.secondary)
                            Text("Tachofoto aufnehmen")
                                .font(.headline)
                            Text("Dient als zusätzlicher Nachweis des Kilometerstands für eine Betriebsprüfung und wird im Backup mitgesichert.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                            Button {
                                openCamera()
                            } label: {
                                Label("Kamera öffnen", systemImage: "camera.fill")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    }
                }
            }
            .navigationTitle("Tachofoto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                if capturedImage != nil {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Speichern") { save() }
                            .disabled(Double(kmString.replacingOccurrences(of: ",", with: ".")) == nil)
                    }
                }
            }
            .onAppear {
                if let last = store.lastOdometerEnd(before: Date()) {
                    kmString = String(Int(last))
                }
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraPickerView(image: $capturedImage, onDismiss: { showCamera = false })
                .ignoresSafeArea()
        }
        .sheet(isPresented: $showPhotoLibrary) {
            PhotoLibraryPickerView(image: $capturedImage, onDismiss: { showPhotoLibrary = false })
                .ignoresSafeArea()
        }
    }

    private func openCamera() {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            showCamera = true
        } else {
            showPhotoLibrary = true
        }
    }

    private func save() {
        guard let img = capturedImage,
              let km = Double(kmString.replacingOccurrences(of: ",", with: ".")),
              let base64 = Self.compress(img) else { return }
        store.addOdometerPhoto(OdometerPhoto(date: date, km: km, imageBase64: base64, note: note))
        OdometerReminderManager.shared.schedule(from: date)
        dismiss()
    }

    /// Skaliert auf max. 1600px Breite und komprimiert als JPEG (Qualität 0.6), damit ein
    /// einzelnes Tachofoto die Backup-Datei nicht unkontrolliert anwachsen lässt.
    static func compress(_ image: UIImage, maxWidth: CGFloat = 1600, quality: CGFloat = 0.6) -> String? {
        let scaleFactor = min(1, maxWidth / image.size.width)
        let targetSize = CGSize(width: image.size.width * scaleFactor, height: image.size.height * scaleFactor)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1   // Pixelmaße = Punktmaße, sonst würde die Gerätebildschirmskala (z. B. 3x) mit einrechnen
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        let scaled = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: targetSize)) }
        return scaled.jpegData(compressionQuality: quality)?.base64EncodedString()
    }
}
