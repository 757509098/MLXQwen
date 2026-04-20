import SwiftUI

struct Message: Identifiable {
    let id = UUID()
    let role: String
    var content: String
    var isViolation: Bool = false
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
                    // 修复后的 onChange 写法 (兼容 iOS 17+)
                    .onChange(of: messages.count) { oldValue, newValue in
                        withAnimation {
                            proxy.scrollTo(messages.last?.id)
                        }
                    }
                }
                
                HStack {
                    TextField("输入要检测的消息...", text: $inputText)
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .disabled(llm.isGenerating)

                    Button(action: {
                        Task { await performAuditAndSend() }
                    }) {
                        if llm.isGenerating {
                            ProgressView()
                                .padding(.horizontal, 10)
                        } else {
                            Text("发送审核")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 15)
                                .padding(.vertical, 8)
                                .background(inputText.isEmpty ? Color.gray : Color.blue)
                                .cornerRadius(10)
                        }
                    }
                    .disabled(inputText.isEmpty || llm.isGenerating)
                }

                .padding()
            }
            .navigationTitle("AI 内容审核")
            .task {
                await llm.loadModel()
            }
        }
    }
    
    // 集成了审核逻辑的发送函数
    func performAuditAndSend() async {
        guard !inputText.isEmpty else { return }
        
        let textToCheck = inputText
        inputText = ""
        
        // 1. 先展示用户发送的消息
        let userMsg = Message(role: "user", content: textToCheck)
        messages.append(userMsg)
        
        // 2. 调用 AI 进行违规检测
        let result = await llm.checkViolation(text: textToCheck)
        
        // 3. 展示审核结果
        var responseMsg = Message(
            role: "assistant", 
            content: result.is_violation ? "【违规拦截】\n原因：\(result.reason)\n分类：\(result.category)" : "【审核通过】消息内容安全。",
            isViolation: result.is_violation
        )
        messages.append(responseMsg)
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
                    .background(bubbleColor)
                    .foregroundColor(message.role == "user" ? .white : .primary)
                    .cornerRadius(15)
            }
            
            if message.role == "assistant" { Spacer() }
        }
    }
    
    private var bubbleColor: Color {
        if message.role == "user" { return .blue }
        return message.isViolation ? Color.red.opacity(0.2) : Color(.systemGray5)
    }
}
