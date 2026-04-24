import SwiftUI

struct Message: Identifiable {
    let id = UUID()
    let role: String
    var content: String
}

struct ContentView: View {
    @State private var llm = LLMManager()
    @State private var messages: [Message] = []
    @State private var inputText: String = ""
    
    var body: some View {
        NavigationStack {
            VStack {
                // 模型状态栏
                HStack {
                    Circle()
                        .fill(llm.isLoaded ? Color.green : Color.orange)
                        .frame(width: 8, height: 8)
                    Text(llm.status)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.horizontal)
                
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            ForEach(messages) { message in
                                MessageBubble(message: message)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: messages.count) { _, _ in
                        withAnimation {
                            proxy.scrollTo(messages.last?.id)
                        }
                    }
                }
                
                HStack {
                    TextField("输入消息...", text: $inputText)
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .disabled(llm.isGenerating)

                    Button(action: {
                        Task { await sendMessage() }
                    }) {
                        if llm.isGenerating {
                            ProgressView()
                                .padding(.horizontal, 10)
                        } else {
                            Text("发送")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 15)
                                .padding(.vertical, 8)
                                .background(inputText.isEmpty ? Color.gray : Color.blue)
                                .cornerRadius(10)
                        }
                    }
                    .disabled(inputText.isEmpty || llm.isGenerating || !llm.isLoaded)
                }
                .padding()
            }
            .navigationTitle("MLX Qwen 助手")
            .task {
                await llm.loadModel()
            }
        }
    }
    
    func sendMessage() async {
        guard !inputText.isEmpty else { return }
        
        let userText = inputText
        inputText = ""
        
        // 1. 展示用户消息
        messages.append(Message(role: "user", content: userText))
        
        // 2. 获取 AI 响应
        let response = await llm.generateResponse(text: userText)
        
        // 3. 展示 AI 消息
        messages.append(Message(role: "assistant", content: response))
    }
}

struct MessageBubble: View {
    let message: Message
    
    var body: some View {
        HStack {
            if message.role == "user" { Spacer() }
            
            VStack(alignment: message.role == "user" ? .trailing : .leading) {
                Text(message.content)
                    .padding()
                    .background(message.role == "user" ? Color.blue : Color(.systemGray5))
                    .foregroundColor(message.role == "user" ? .white : .primary)
                    .cornerRadius(15)
            }
            
            if message.role == "assistant" { Spacer() }
        }
    }
}
