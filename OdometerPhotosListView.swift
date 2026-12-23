import SwiftUI
import UIKit

struct OdometerPhotosListView: View {
    @EnvironmentObject var store: DataStore
    @EnvironmentObject var proMgr: ProManager
    @State private var showCapture = false
    @State private var showUpgrade = false
    @State private var reminderEnabled = OdometerReminderManager.shared.isEnabled

    private var sortedPhotos: [OdometerPhoto] {
        store.odometerPhotos.sorted { $0.date > $1.date }
    }

    var body: some View {
        List {
            Section {
                Toggle("Monatliche Erinnerung", isOn: $reminderEnabled)
                    .onChange(of: reminderEnabled) { _, newValue in
                        OdometerReminderManager.shared.isEnabled = newValue
                        if newValue { OdometerReminderManager.shared.schedule(from: store.lastOdometerPhotoDate) }
                    }
            } footer: {
                Text("Erinnert alle 30 Tage daran, ein neues Tachofoto aufzunehmen.")
            }

            Section {
                Button {
                    guard proMgr.fahrtenbuchAccessGranted else { showUpgrade = true; return }
                    showCapture = true
                } label: {
                    Label("Tachofoto aufnehmen", systemImage: "camera.fill")
                }
                .disabled(!store.fahrtenbuchModusEnabled)
            } footer: {
                if !store.fahrtenbuchModusEnabled {
                    // Nur bei aktivem Fahrtenbuchmodus wird die Prüfsumme des Fotos in die
                    // Hashkette aufgenommen (DataStore.addOdometerPhoto) – ohne Modus gäbe es
                    // sonst ein Foto ohne den eigentlichen Nachweis seiner Unverändertheit.
                    Text("Bitte zuerst den Fahrtenbuchmodus aktivieren, damit das Foto zusammen mit seiner Prüfsumme in die geschützte Dokumentation aufgenommen wird.")
                }
            }

            if !sortedPhotos.isEmpty {
                Section("Gespeicherte Tachofotos") {
                    ForEach(sortedPhotos) { photo in
                        HStack(spacing: 12) {
                            thumbnail(for: photo)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(photo.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.subheadline.bold())
                                Text("\(Int(photo.km)) km")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if !photo.note.isEmpty {
                                    Text(photo.note)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onDelete { offsets in
                        for i in offsets { store.deleteOdometerPhoto(sortedPhotos[i].id) }
                    }
                }
            }
        }
        .navigationTitle("Tachofotos")
        .sheet(isPresented: $showCapture) {
            OdometerPhotoCaptureView().environmentObject(store)
        }
        .sheet(isPresented: $showUpgrade) {
            FahrtenbuchPlusUpgradeView().environmentObject(proMgr)
        }
    }

    @ViewBuilder
    private func thumbnail(for photo: OdometerPhoto) -> some View {
        if let data = store.odometerPhotoImage(for: photo), let img = UIImage(data: data) {
            Image(uiImage: img)
                .resizable()
                .scaledToFill()
                .frame(width: 50, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(.tertiarySystemFill))
                .frame(width: 50, height: 50)
                .overlay(Image(systemName: "photo").foregroundStyle(.secondary))
        }
    }
}
