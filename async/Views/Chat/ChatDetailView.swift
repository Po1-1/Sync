//
//  ChatDetailView.swift
//  async
//

import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import Combine

struct ChatDetailView: View {
    @EnvironmentObject var viewModel: AppViewModel
    var event: Event
    
    // FIX BUG: Hapus @State agar tidak kena cache saat ganti grup chat
    let chatType: String
    
    @State private var messageText            = ""
    @State private var messageToEdit: UUID?   = nil
    
    @State private var showCamera             = false
    @State private var capturedImage: UIImage? = nil
    @State private var showPhotoPicker        = false
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var showDocumentPicker     = false
    @State private var showPollCreator        = false
    @State private var isAIGenerating         = false

    @StateObject private var audioRecorder    = AudioRecorder()
    
    private var navTitle: String {
        if chatType == "AI" {
            return "AI Assistant"
        }
        if let groupId = UUID(uuidString: chatType),
           let group = viewModel.groupChats.first(where: { $0.id == groupId }) {
            return group.name
        }
        return "Chat Area"
    }

    var body: some View {
        VStack(spacing: 0) {
            Divider().background(ChatDS.border)
            messagesArea
            inputArea
        }
        .background(ChatDS.bgPrimary.ignoresSafeArea())
        .navigationTitle(navTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(ChatDS.bgPrimary, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        
        .fullScreenCover(isPresented: $showCamera) { CameraPicker(image: $capturedImage).ignoresSafeArea() }
        .onChange(of: capturedImage) { _, newImage in
            if let img = newImage { sendAttachment(type: .photo, content: "", image: img); capturedImage = nil }
        }
        .photosPicker(isPresented: $showPhotoPicker, selection: $selectedPhotoItem, matching: .images)
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self), let uiImage = UIImage(data: data) {
                    await MainActor.run { sendAttachment(type: .photo, content: "", image: uiImage); selectedPhotoItem = nil }
                } else {
                    await MainActor.run { selectedPhotoItem = nil }
                }
            }
        }
        .fileImporter(isPresented: $showDocumentPicker, allowedContentTypes: [.item], allowsMultipleSelection: false) { result in
            if case .success(let urls) = result, let fileName = urls.first?.lastPathComponent {
                sendAttachment(type: .document, content: fileName)
            }
        }
        .sheet(isPresented: $showPollCreator) {
            CreatePollView { question, options in
                let pollOptions = options.map { PollOption(text: $0, votes: 0, hasVoted: false) }
                sendAttachment(type: .poll, content: "", poll: PollData(question: question, options: pollOptions))
            }
        }
    }
    
    // MARK: - Messages Area
    @ViewBuilder
    private var messagesArea: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 2) {
                    let filteredIndices = getFilteredMessageIndices()

                    if filteredIndices.isEmpty {
                        emptyChannelView
                    } else {
                        ForEach(filteredIndices, id: \.self) { index in
                            let isCurrentUser = viewModel.messages[index].senderName == (viewModel.currentUser?.name ?? "")
                            let isAI = viewModel.messages[index].senderName == "AI Assistant"

                            if isAI && chatType == "AI" {
                                AIReplyView(message: $viewModel.messages[index]).id(index)
                            } else {
                                ChatBubbleView(
                                    message: $viewModel.messages[index],
                                    isCurrentUser: isCurrentUser,
                                    onEdit: { if isCurrentUser { startEditing(message: viewModel.messages[index]) } }
                                ).id(index)
                            }
                        }.padding(.top, 12)
                    }
                    if isAIGenerating && chatType == "AI" { aiTypingIndicator.id("AILoading") }
                }
                .padding(.horizontal, 16)
                .onChange(of: viewModel.messages.count) { _, _ in
                    if let last = getFilteredMessageIndices().last { withAnimation { proxy.scrollTo(last, anchor: .bottom) } }
                }
                .onChange(of: isAIGenerating) { _, generating in
                    if generating { withAnimation { proxy.scrollTo("AILoading", anchor: .bottom) } }
                }
            }.background(ChatDS.bgPrimary)
        }
    }

    @ViewBuilder
    private var emptyChannelView: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().fill(chatType == "AI" ? ChatDS.purpleMuted : ChatDS.indigoMuted).frame(width: 64, height: 64)
                Image(systemName: chatType == "AI" ? "sparkles" : "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 26, weight: .semibold)).foregroundStyle(chatType == "AI" ? AnyShapeStyle(ChatDS.aiGradient) : AnyShapeStyle(ChatDS.brandGradient))
            }
            Text(getEmptyMessage()).font(.system(size: 14)).foregroundColor(.secondary).multilineTextAlignment(.center).padding(.horizontal, 40)
        }.frame(maxWidth: .infinity).padding(.top, 80)
    }

    @ViewBuilder
    private var aiTypingIndicator: some View {
        HStack(spacing: 8) {
            ZStack {
                Circle().fill(ChatDS.purpleMuted).frame(width: 30, height: 30)
                Image(systemName: "sparkles").font(.system(size: 13)).foregroundStyle(ChatDS.aiGradient)
            }
            HStack(spacing: 4) { ForEach(0..<3) { _ in Circle().fill(ChatDS.purple).frame(width: 6, height: 6).opacity(0.7) } }
            .padding(.horizontal, 12).padding(.vertical, 8).background(ChatDS.purpleMuted).clipShape(Capsule())
        }.padding(.vertical, 4)
    }

    // MARK: - Input Area
    @ViewBuilder
    private var inputArea: some View {
        if event.isEnded == true {
            readOnlyBanner(text: "This event has ended. The Chat Room is read-only.")
        } else if isInputDisabled() {
            readOnlyBanner(text: getEmptyMessage())
        } else {
            VStack(spacing: 0) {
                if messageToEdit != nil && chatType != "AI" {
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 2).fill(ChatDS.indigo).frame(width: 3, height: 16)
                        Text("Editing message...").font(.system(size: 12, weight: .medium)).foregroundColor(ChatDS.indigo)
                        Spacer()
                        Button(action: { messageToEdit = nil; messageText = "" }) { Image(systemName: "xmark.circle.fill").foregroundColor(Color.secondary).font(.system(size: 16)) }
                    }.padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 6)
                }

                Divider().background(ChatDS.border)

                HStack(spacing: 10) {
                    if chatType != "AI" {
                        Menu {
                            Button(action: { showCamera = true }) { Label("Kamera", systemImage: "camera") }
                            Button(action: { showPhotoPicker = true }) { Label("Galeri Foto", systemImage: "photo.on.rectangle.angled") }
                            Button(action: { showDocumentPicker = true }) { Label("Dokumen / File", systemImage: "doc") }
                            Button(action: { showPollCreator = true }) { Label("Polling", systemImage: "chart.bar.fill") }
                        } label: {
                            ZStack {
                                Circle().fill(ChatDS.indigoMuted).frame(width: 36, height: 36)
                                Image(systemName: "plus").font(.system(size: 16, weight: .bold)).foregroundStyle(ChatDS.brandGradient)
                            }
                        }
                    }

                    if audioRecorder.isRecording {
                        HStack(spacing: 8) {
                            Circle().fill(ChatDS.danger).frame(width: 8, height: 8)
                            Text("Recording...").font(.system(size: 14)).foregroundColor(ChatDS.danger)
                            Spacer()
                            Button(action: { audioRecorder.stopRecording() }) { Image(systemName: "trash.fill").foregroundColor(ChatDS.danger) }
                        }
                        .padding(.horizontal, 14).padding(.vertical, 10).background(RoundedRectangle(cornerRadius: 20).fill(ChatDS.danger.opacity(0.1)))
                    } else {
                        TextField(chatType == "AI" ? "Ask AI Assistant..." : "Type a message...", text: $messageText)
                            .font(.system(size: 15))
                            .padding(.horizontal, 14).padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 20).fill(ChatDS.bgElevated))
                            .overlay(RoundedRectangle(cornerRadius: 20).stroke(ChatDS.border, lineWidth: 1))
                            .disabled(isAIGenerating)
                    }

                    HStack(spacing: 8) {
                        if chatType != "AI" {
                            Button(action: {
                                if audioRecorder.isRecording {
                                    audioRecorder.stopRecording()
                                    if let url = audioRecorder.audioFileURL {
                                        sendAttachment(type: .audio, content: "", audioName: url.lastPathComponent)
                                    }
                                } else { audioRecorder.startRecording() }
                            }) {
                                Image(systemName: audioRecorder.isRecording ? "stop.circle.fill" : "mic.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(audioRecorder.isRecording ? ChatDS.danger : ChatDS.indigo)
                            }
                        }
                        
                        Button(action: {
                            if !messageText.isEmpty && !isAIGenerating { sendMessage() }
                        }) {
                            ZStack {
                                Circle()
                                    .fill(messageText.isEmpty || isAIGenerating ? AnyShapeStyle(Color.gray.opacity(0.4)) : AnyShapeStyle(chatType == "AI" ? ChatDS.aiGradient : ChatDS.brandGradient))
                                    .frame(width: 36, height: 36)
                                if isAIGenerating {
                                    ProgressView().tint(.white).scaleEffect(0.7)
                                } else {
                                    Image(systemName: chatType == "AI" ? "sparkles" : "paperplane.fill")
                                        .font(.system(size: 14, weight: .bold)).foregroundColor(.white).offset(x: chatType == "AI" ? 0 : -1)
                                }
                            }
                        }.disabled(messageText.isEmpty || isAIGenerating)
                    }
                }
                .padding(.horizontal, 12).padding(.vertical, 10).background(ChatDS.bgSurface)
            }
        }
    }

    private func readOnlyBanner(text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.fill").font(.system(size: 12)).foregroundColor(.secondary)
            Text(text).font(.system(size: 13)).foregroundColor(.secondary)
        }.frame(maxWidth: .infinity).padding(.vertical, 14).background(ChatDS.bgElevated).overlay(Rectangle().fill(ChatDS.border).frame(height: 1), alignment: .top)
    }
    
    // MARK: - Helper Functions
    
    private func getFilteredMessageIndices() -> [Int] {
        return viewModel.messages.indices.filter { i in
            let msg = viewModel.messages[i]
            guard msg.eventId == event.id.uuidString else { return false }
            
            if chatType == "AI" {
                return msg.divisionId == "AI_\(viewModel.currentUser?.id.uuidString ?? "")"
            } else {
                return msg.divisionId == chatType
            }
        }
    }

    private func isInputDisabled() -> Bool { return false }

    private func getEmptyMessage() -> String {
        if chatType == "AI" { return "Hi! I'm your AI Assistant. Need event theme ideas, games, or help solving committee issues? Just ask!" }
        return "No messages yet."
    }

    private func startEditing(message: ChatMessage) {
        messageText   = message.content
        messageToEdit = message.id
    }

    private func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let textToSend = messageText
        if let editId = messageToEdit, let index = viewModel.messages.firstIndex(where: { $0.id == editId }) {
            viewModel.messages[index].content  = textToSend
            viewModel.messages[index].isEdited = true
            messageToEdit = nil
        } else {
            sendAttachment(type: .none, content: textToSend)
            if chatType == "AI" { fetchAIReply(for: textToSend) }
        }
        messageText = ""
    }

    private func sendAttachment(type: AttachmentType, content: String, image: UIImage? = nil, audioName: String? = nil, poll: PollData? = nil) {
        let isGen = false
        var targetDivision = chatType
        if chatType == "AI" {
            targetDivision = "AI_\(viewModel.currentUser?.id.uuidString ?? "")"
        }

        let newMsg = ChatMessage(
            eventId: event.id.uuidString,
            senderName: viewModel.currentUser?.name ?? "User",
            content: type == .photo && image == nil ? "Photo Sent" : content,
            isGeneral: isGen,
            divisionId: targetDivision,
            attachment: type,
            pollData: poll,
            attachedImage: image,
            audioFileName: audioName
        )
        viewModel.messages.append(newMsg)
    }

    private func fetchAIReply(for prompt: String) {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        isAIGenerating = true
        let apiKey = "ISI_KEY_NANTI"
        guard let url = URL(string: "https://api.groq.com/openai/v1/chat/completions") else { return }
        let systemPrompt = "You are a friendly, creative, and smart AI assistant dedicated to helping campus event committees. Use casual, modern, yet professional English. Help users with theme ideas, event solutions, or general discussions. Answer directly without unnecessary filler."
        let parameters: [String: Any] = [
            "model": "llama-3.1-8b-instant",
            "messages": [["role": "system", "content": systemPrompt], ["role": "user", "content": prompt]],
            "temperature": 0.7
        ]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
        URLSession.shared.dataTask(with: request) { data, _, error in
            DispatchQueue.main.async {
                self.isAIGenerating = false
                if let error = error { self.sendAIResponse("Connection failed: \(error.localizedDescription)"); return }
                guard let data = data else { return }
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if let errDict = json["error"] as? [String: Any], let errMsg = errDict["message"] as? String {
                        self.sendAIResponse("API Error: \(errMsg)"); return
                    }
                    if let choices = json["choices"] as? [[String: Any]], let first = choices.first, let message = first["message"] as? [String: Any], let text = message["content"] as? String {
                        self.sendAIResponse(text)
                    } else { self.sendAIResponse("Sorry, the response format was not recognised.") }
                }
            }
        }.resume()
    }

    private func sendAIResponse(_ text: String) {
        guard let user = viewModel.currentUser else { return }
        let newMsg = ChatMessage(
            eventId: event.id.uuidString,
            senderName: "AI Assistant",
            content: text.trimmingCharacters(in: .whitespacesAndNewlines),
            isGeneral: false,
            divisionId: "AI_\(user.id.uuidString)",
            attachment: .none
        )
        viewModel.messages.append(newMsg)
    }
}

// Subcomponents UI (Biarkan tetap sama)
struct AIReplyView: View {
    @Binding var message: ChatMessage
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle().fill(ChatDS.purpleMuted).frame(width: 30, height: 30)
                Image(systemName: "sparkles").font(.system(size: 12, weight: .bold)).foregroundStyle(ChatDS.aiGradient)
            }.padding(.top, 2)
            VStack(alignment: .leading, spacing: 6) {
                Text("AI Assistant").font(.system(size: 11, weight: .bold)).foregroundColor(ChatDS.purple)
                Text(message.content).font(.system(size: 15)).foregroundColor(.primary).fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
                if message.isEdited { Text("Edited").font(.system(size: 10)).foregroundStyle(.tertiary).italic() }
            }
            Spacer(minLength: 40)
        }.padding(.vertical, 8).overlay(Rectangle().fill(ChatDS.border).frame(height: 1), alignment: .bottom)
    }
}

struct ChatBubbleView: View {
    @Binding var message: ChatMessage
    var isCurrentUser: Bool
    var onEdit: () -> Void

    var body: some View {
        let isAI = message.senderName == "AI Assistant"
        HStack(alignment: .bottom, spacing: 8) {
            if isCurrentUser { Spacer(minLength: 60) }
            if !isCurrentUser {
                ZStack {
                    Circle().fill(isAI ? ChatDS.purpleMuted : ChatDS.indigoMuted).frame(width: 30, height: 30)
                    if isAI { Image(systemName: "sparkles").font(.system(size: 12, weight: .bold)).foregroundStyle(ChatDS.aiGradient) }
                    else { Text(String(message.senderName.prefix(1)).uppercased()).font(.system(size: 12, weight: .bold)).foregroundStyle(ChatDS.brandGradient) }
                }
            }
            VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 3) {
                if !isCurrentUser {
                    HStack(spacing: 4) { Text(message.senderName).font(.system(size: 11, weight: .bold)).foregroundColor(isAI ? ChatDS.purple : ChatDS.indigo) }.padding(.leading, 4)
                }
                if message.attachment != .none { AttachmentPreview(message: $message, isCurrentUser: isCurrentUser) }
                if !message.content.isEmpty && message.attachment == .none {
                    Text(message.content).font(.system(size: 15)).foregroundColor(isCurrentUser ? .white : .primary).padding(.horizontal, 14).padding(.vertical, 10)
                        .background(isCurrentUser ? AnyShapeStyle(ChatDS.brandGradient) : isAI ? AnyShapeStyle(ChatDS.aiGradient) : AnyShapeStyle(Color(UIColor { t in t.userInterfaceStyle == .dark ? UIColor(red: 0.20, green: 0.20, blue: 0.28, alpha: 1) : UIColor(red: 0.93, green: 0.93, blue: 0.97, alpha: 1) })))
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)).shadow(color: isCurrentUser ? ChatDS.indigo.opacity(0.22) : (isAI ? ChatDS.purple.opacity(0.20) : .clear), radius: 6, y: 3)
                        .contextMenu {
                            Button { react(with: "👍") } label: { Label("Thumbs Up", systemImage: "hand.thumbsup") }
                            Button { react(with: "❤️") } label: { Label("Heart", systemImage: "heart") }
                            if isCurrentUser && !isAI {
                                if message.isEditable { Button(action: onEdit) { Label("Edit Message", systemImage: "pencil") } }
                                else { Text("Edit window has expired") }
                            }
                        }
                }
                HStack(spacing: 6) {
                    if message.isEdited { Text("Edited").font(.system(size: 10)).foregroundStyle(.tertiary).italic() }
                    if !message.reactions.isEmpty {
                        HStack(spacing: 2) { ForEach(message.reactions, id: \.self) { emoji in Text(emoji).font(.system(size: 12)) } }
                        .padding(.horizontal, 8).padding(.vertical, 3).background(Capsule().fill(Color(UIColor.secondarySystemBackground)))
                    }
                }
            }
            if !isCurrentUser { Spacer(minLength: 60) }
        }.padding(.vertical, 4)
    }
    private func react(with emoji: String) { if !message.reactions.contains(emoji) { message.reactions.append(emoji) } }
}

struct AttachmentPreview: View {
    @Binding var message: ChatMessage
    var isCurrentUser: Bool
    @StateObject private var audioPlayer = AudioPlayer()

    var body: some View {
        switch message.attachment {
        case .photo:
            if let actualImage = message.attachedImage {
                Image(uiImage: actualImage).resizable().scaledToFill().frame(width: 210, height: 210).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)).shadow(color: ChatDS.indigo.opacity(0.12), radius: 8, y: 4)
            } else {
                ZStack { RoundedRectangle(cornerRadius: 16, style: .continuous).fill(ChatDS.indigoMuted).frame(width: 210, height: 150); Image(systemName: "photo.fill").font(.system(size: 36)).foregroundStyle(ChatDS.brandGradient) }
            }
        case .document:
            HStack(spacing: 12) {
                ZStack { RoundedRectangle(cornerRadius: 10, style: .continuous).fill(ChatDS.warning.opacity(0.15)).frame(width: 40, height: 40); Image(systemName: "doc.fill").foregroundColor(ChatDS.warning).font(.system(size: 18, weight: .semibold)) }
                VStack(alignment: .leading, spacing: 2) { Text(message.content).font(.system(size: 13, weight: .semibold)).lineLimit(1).foregroundColor(isCurrentUser ? .white : .primary); Text("Document").font(.system(size: 11)).foregroundColor(isCurrentUser ? .white.opacity(0.7) : .secondary) }
            }.padding(12).background(isCurrentUser ? AnyShapeStyle(ChatDS.brandGradient) : AnyShapeStyle(Color(UIColor.secondarySystemBackground))).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        case .audio:
            Button(action: { audioPlayer.isPlaying ? audioPlayer.stopAudio() : audioPlayer.playAudio(fileName: message.audioFileName ?? "") }) {
                HStack(spacing: 12) {
                    ZStack { Circle().fill(isCurrentUser ? Color.white.opacity(0.20) : ChatDS.indigoMuted).frame(width: 36, height: 36); Image(systemName: audioPlayer.isPlaying ? "stop.fill" : "play.fill").font(.system(size: 14, weight: .bold)).foregroundColor(isCurrentUser ? .white : ChatDS.indigo) }
                    Capsule().fill(isCurrentUser ? Color.white.opacity(0.35) : ChatDS.indigoMuted).frame(width: 90, height: 4)
                    Text("Voice Note").font(.system(size: 12, weight: .medium)).foregroundColor(isCurrentUser ? .white.opacity(0.85) : .secondary)
                }.padding(.horizontal, 14).padding(.vertical, 10).background(isCurrentUser ? AnyShapeStyle(ChatDS.brandGradient) : AnyShapeStyle(Color(UIColor.secondarySystemBackground))).clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            }.buttonStyle(.plain)
        case .poll:
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) { Image(systemName: "chart.bar.fill").foregroundStyle(ChatDS.brandGradient).font(.system(size: 14)); Text(message.pollData?.question ?? "").font(.system(size: 14, weight: .bold)).foregroundColor(.primary) }
                if let pollData = message.pollData {
                    ForEach(pollData.options) { option in
                        Button(action: { handleVote(for: option.id) }) {
                            ZStack(alignment: .leading) {
                                let fraction = pollData.totalVotes > 0 ? CGFloat(option.votes) / CGFloat(pollData.totalVotes) : 0
                                GeometryReader { geo in RoundedRectangle(cornerRadius: 6, style: .continuous).fill(ChatDS.indigoMuted).frame(width: geo.size.width * fraction).animation(.spring(response: 0.4), value: fraction) }
                                HStack {
                                    Text(option.text).font(.system(size: 13, weight: option.hasVoted ? .bold : .regular)).foregroundColor(.primary)
                                    Spacer()
                                    if option.votes > 0 { Text("\(option.votes)").font(.system(size: 11, weight: .semibold)).foregroundColor(ChatDS.indigo) }
                                    if option.hasVoted { Image(systemName: "checkmark.circle.fill").foregroundStyle(ChatDS.brandGradient).font(.system(size: 14)) }
                                }.padding(.horizontal, 12).padding(.vertical, 10)
                            }.frame(height: 40).background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color(UIColor.tertiarySystemBackground))).overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(option.hasVoted ? ChatDS.indigo.opacity(0.35) : Color.clear, lineWidth: 1.5))
                        }.buttonStyle(.plain)
                    }
                }
            }.padding(14).frame(width: 270).background(Color(UIColor.secondarySystemBackground)).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(ChatDS.indigo.opacity(0.12), lineWidth: 1))
        default: EmptyView()
        }
    }
    private func handleVote(for optionId: UUID) {
        guard var poll = message.pollData else { return }
        if let index = poll.options.firstIndex(where: { $0.id == optionId }) {
            if poll.options[index].hasVoted { poll.options[index].hasVoted = false; poll.options[index].votes -= 1 }
            else {
                for i in 0..<poll.options.count { if poll.options[i].hasVoted { poll.options[i].hasVoted = false; poll.options[i].votes -= 1 } }
                poll.options[index].hasVoted = true; poll.options[index].votes += 1
            }
        }
        message.pollData = poll
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.presentationMode) var presentationMode
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController(); picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary; picker.delegate = context.coordinator; return picker
    }
    func updateUIViewController(_ ui: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage { parent.image = img }
            parent.presentationMode.wrappedValue.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.presentationMode.wrappedValue.dismiss() }
    }
}

struct CreatePollView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var question = ""
    @State private var options: [String] = ["", ""]
    var onSend: (_ question: String, _ options: [String]) -> Void
    private var validOptions: [String] { options.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty } }
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 12) { Image(systemName: "chart.bar.fill").foregroundStyle(ChatDS.brandGradient).font(.system(size: 16)); TextField("Type the poll question...", text: $question).font(.system(size: 15)) }.padding(.vertical, 4)
                } header: { Text("Question").font(.system(size: 11, weight: .semibold)).foregroundColor(.secondary).textCase(.uppercase).tracking(0.5) }
                Section {
                    ForEach(0..<options.count, id: \.self) { index in
                        HStack(spacing: 10) {
                            Text("\(index + 1)").font(.system(size: 12, weight: .bold)).foregroundColor(ChatDS.indigo).frame(width: 20)
                            TextField("Option \(index + 1)", text: Binding(get: { options[index] }, set: { options[index] = $0 })).font(.system(size: 15))
                        }.padding(.vertical, 4)
                    }
                    Button(action: { options.append("") }) { Label("Add Option", systemImage: "plus.circle.fill").font(.system(size: 14, weight: .medium)).foregroundStyle(ChatDS.brandGradient) }
                } header: { Text("Answer Choices").font(.system(size: 11, weight: .semibold)).foregroundColor(.secondary).textCase(.uppercase).tracking(0.5) }
            }
            .listStyle(.insetGrouped).navigationTitle("Create Poll").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.secondary) }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") { onSend(question, validOptions); presentationMode.wrappedValue.dismiss() }.font(.system(size: 15, weight: .bold)).foregroundStyle(question.isEmpty || validOptions.count < 2 ? AnyShapeStyle(Color.secondary) : AnyShapeStyle(ChatDS.brandGradient)).disabled(question.isEmpty || validOptions.count < 2)
                }
            }
        }
    }
}
