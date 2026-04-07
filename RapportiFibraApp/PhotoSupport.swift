import SwiftUI
import PhotosUI
import UIKit

struct JobPhotosView: View {
    @Binding var job: JobEntry
    @State private var photoPickerItem: PhotosPickerItem?
    @State private var showSourceDialog = false
    @State private var showCamera = false
    @State private var showCameraUnavailable = false
    @State private var capturedImage: UIImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button("Aggiungi foto") { showSourceDialog = true }

            if job.photos.isEmpty {
                Text("Nessuna foto caricata").foregroundStyle(.secondary)
            } else {
                ScrollView(.horizontal) {
                    HStack(spacing: 12) {
                        ForEach(job.photos) { photo in
                            if let image = UIImage(data: photo.imageData) {
                                ZStack(alignment: .topTrailing) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 140, height: 140)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))

                                    Button {
                                        job.photos.removeAll { $0.id == photo.id }
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.title2)
                                            .foregroundStyle(.white, .black.opacity(0.7))
                                    }
                                    .padding(6)
                                }
                            }
                        }
                    }
                }
            }
        }
        .confirmationDialog("Aggiungi foto", isPresented: $showSourceDialog, titleVisibility: .visible) {
            PhotosPicker(selection: $photoPickerItem, matching: .images) {
                Text("Scegli dalla libreria")
            }

            Button("Scatta foto") {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    showCamera = true
                } else {
                    showCameraUnavailable = true
                }
            }
        }
        .onChange(of: photoPickerItem) { _, newValue in
            guard let newValue else { return }
            Task {
                if let data = try? await newValue.loadTransferable(type: Data.self) {
                    await MainActor.run {
                        job.photos.append(JobPhoto(imageData: data))
                    }
                }
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraPicker(image: $capturedImage)
        }
        .onChange(of: capturedImage) { _, newValue in
            guard let image = newValue else { return }
            if let data = image.jpegData(compressionQuality: 0.8) {
                job.photos.append(JobPhoto(imageData: data))
            }
            capturedImage = nil
        }
        .alert("Camera non disponibile", isPresented: $showCameraUnavailable) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Su questo dispositivo la camera non è disponibile.")
        }
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    @Environment(\.dismiss) private var dismiss
    @Binding var image: UIImage?

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image
            }
            parent.dismiss()
        }
    }
}
