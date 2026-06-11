//
//  ChatRoomView.swift
//  async
//

import SwiftUI
import AVFoundation
import Combine

// MARK: - Audio Managers

class AudioRecorder: NSObject, ObservableObject, AVAudioRecorderDelegate {
    var audioRecorder: AVAudioRecorder?
    @Published var isRecording = false
    var audioFileURL: URL?

    override init() { super.init() }

    func startRecording() {
        AVAudioApplication.requestRecordPermission { allowed in
            DispatchQueue.main.async { if allowed { self.beginRecord() } }
        }
    }

    private func beginRecord() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default)
            try session.setActive(true)
            let docPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let fileName = docPath.appendingPathComponent("VN_\(UUID().uuidString).m4a")
            self.audioFileURL = fileName
            let settings = [AVFormatIDKey: Int(kAudioFormatMPEG4AAC), AVSampleRateKey: 12000,
                            AVNumberOfChannelsKey: 1, AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue]
            audioRecorder = try AVAudioRecorder(url: fileName, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.record()
            isRecording = true
        } catch { print("Recording failed") }
    }

    func stopRecording() { audioRecorder?.stop(); isRecording = false }
}

class AudioPlayer: NSObject, ObservableObject, AVAudioPlayerDelegate {
    var audioPlayer: AVAudioPlayer?
    @Published var isPlaying = false

    override init() { super.init() }

    func playAudio(fileName: String) {
        let docPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let url = docPath.appendingPathComponent(fileName)
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            audioPlayer?.play()
            isPlaying = true
        } catch { print("Playback failed") }
    }

    func stopAudio() { audioPlayer?.stop(); isPlaying = false }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) { isPlaying = false }
}

// MARK: - DS Colours (Bisa diakses dari file lain)

enum ChatDS {
    static let indigo       = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let indigoLight  = Color(red: 0.44, green: 0.49, blue: 0.97)
    static let indigoMuted  = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.12)
    static let purple       = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let purpleMuted  = Color(red: 0.58, green: 0.28, blue: 0.90).opacity(0.14)
    static let success      = Color(red: 0.13, green: 0.73, blue: 0.53)
    static let warning      = Color(red: 0.97, green: 0.56, blue: 0.18)
    static let danger       = Color(red: 0.94, green: 0.27, blue: 0.27)

    static let bgSurface = Color(UIColor { t in t.userInterfaceStyle == .dark ? UIColor(red: 0.13, green: 0.13, blue: 0.18, alpha: 1) : .white })
    static let bgPrimary = Color(UIColor { t in t.userInterfaceStyle == .dark ? UIColor(red: 0.09, green: 0.09, blue: 0.12, alpha: 1) : UIColor(red: 0.97, green: 0.97, blue: 0.99, alpha: 1) })
    static let bgElevated = Color(UIColor { t in t.userInterfaceStyle == .dark ? UIColor(red: 0.17, green: 0.17, blue: 0.24, alpha: 1) : UIColor(red: 0.95, green: 0.95, blue: 0.99, alpha: 1) })
    static let border = Color(UIColor { t in t.userInterfaceStyle == .dark ? UIColor(white: 1, alpha: 0.07) : UIColor(white: 0, alpha: 0.07) })

    static let brandGradient = LinearGradient(colors: [indigo, purple], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let aiGradient = LinearGradient(colors: [purple, Color(red: 0.38, green: 0.18, blue: 0.72)], startPoint: .topLeading, endPoint: .bottomTrailing)
}

// MARK: - Main View (Community Lobi)

struct ChatRoomView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var expandedEventId: UUID? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                ChatDS.bgPrimary.ignoresSafeArea()
                
                if viewModel.userEvents.isEmpty {
                    emptyCommunityState
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            ForEach(viewModel.userEvents) { event in
                                communitySection(for: event)
                            }
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Chats")
        }
    }

    @ViewBuilder
    private func communitySection(for event: Event) -> some View {
        NavigationLink(destination: EventGroupChatListView(event: event)) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(ChatDS.brandGradient).frame(width: 48, height: 48)
                    Text(String(event.name.prefix(1)).uppercased()).font(.system(size: 20, weight: .bold)).foregroundColor(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(event.name).font(.system(size: 16, weight: .bold)).foregroundColor(.primary)
                    Text("Committee Community").font(.system(size: 13)).foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundColor(.gray).font(.system(size: 14, weight: .semibold))
            }
            .padding().background(ChatDS.bgSurface)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(ChatDS.border, lineWidth: 1))
            .padding(.horizontal, 16).shadow(color: Color.black.opacity(0.04), radius: 8, y: 3)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var emptyCommunityState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bubble.left.and.exclamationmark.bubble.right").font(.system(size: 40)).foregroundColor(.gray.opacity(0.6))
            Text("No Communities Yet").font(.headline).foregroundColor(.secondary)
        }.frame(maxHeight: .infinity)
    }
}
