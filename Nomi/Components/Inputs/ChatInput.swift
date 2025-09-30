import SwiftUI
import Combine

struct ChatInput: View {
    @EnvironmentObject var chatController: ChatController
    @Binding var text: String
    var toChannelId: String
    var repliedToMessageId: String?
    @State private var selectedImage: UIImage?
    @State private var isImageExpanded: Bool = false
    @State private var isImagePickerPresented: Bool = false
    @State private var isButtonVisible = false
    @State private var dynamicHeight: CGFloat = 40

    var body: some View {
        HStack {
            if let selectedImage = selectedImage {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: selectedImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 75, height: 75)
                        .onTapGesture {
                            isImageExpanded.toggle()
                        }

                    Button {
                        self.selectedImage = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .resizable()
                            .frame(width: 20, height: 20)
                            .foregroundColor(.red)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                }
            } else {
                Button {
                    isImagePickerPresented.toggle()
                } label: {
                    Image(systemName: "plus.circle")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 25, height: 25)
                        .foregroundColor(Color.gray)
                        .background(Color.white)
                }
            }

            GeometryReader { geometry in
                HStack {
                    ZStack(alignment: .leading) {
                        if text.isEmpty {
                            Text("Bericht... ")
                                .foregroundColor(.gray)
                                .zIndex(1)
                                .padding(10)
                        }

                        GrowingTextEditor(
                            text: $text,
                            dynamicHeight: $dynamicHeight,
                            maxHeight: 80,
                            availableWidth: geometry.size.width - 60
                        )
                        .accessibilityIdentifier("chatInput")
                        .frame(height: dynamicHeight)
                        .padding(4)
                        .background(Color("nomi_appbar"))
                        .cornerRadius(25)
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        .onChange(of: text) { newValue in
                            if newValue.count > 1024 {
                                text = String(newValue.prefix(1024))
                            }
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isButtonVisible = !newValue.isEmpty
                            }
                        }
                        .onChange(of: selectedImage) { _ in
                            withAnimation(.easeInOut(duration: 0.2)) {
                                if let _ = selectedImage {
                                    isButtonVisible = true
                                } else {
                                    isButtonVisible = false
                                }
                            }
                        }
                    }

                    if isButtonVisible {
                        Button {
                            if let selectedImage = selectedImage,
                               let imageData = selectedImage.jpegData(compressionQuality: 0.5) {
                                chatController.sendMessage(toChannelId: toChannelId, imageData: imageData, replyToMessageId: repliedToMessageId)
                                self.selectedImage = nil
                            } else if !chatController.message.isEmpty {
                                chatController.sendMessage(toChannelId: toChannelId, message: text, replyToMessageId: repliedMessageId)
                                chatController.message = ""
                            }
                        } label: {
                            Image(systemName: "paperplane.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 20, height: 20)
                                .foregroundColor(.white)
                                .padding(10)
                                .background(Color("cerulean"))
                                .transition(.scale)
                        }
                        .disabled(selectedImage == nil && chatController.message.isEmpty)
                        .clipShape(Circle())
                        .animation(.easeInOut(duration: 0.3), value: isButtonVisible)
                        .accessibilityIdentifier("sendChatButton")
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .frame(height: max(dynamicHeight + 10, 50))
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 10)
        .sheet(isPresented: $isImagePickerPresented) {
            PhotoPicker(selectedImage: $selectedImage)
                .edgesIgnoringSafeArea(.all)
        }
        .sheet(isPresented: $isImageExpanded) {
            if let selectedImage = selectedImage {
                VStack {
                    Spacer()
                    Image(uiImage: selectedImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    Spacer()
                }
                .background(Color.white)
                .gesture(TapGesture().onEnded {
                    isImageExpanded = false
                })
            }
        }
    }
}
