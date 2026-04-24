import Foundation
import MLX
import MLXLLM
import MLXLMCommon
import SwiftUI
internal import Tokenizers

@Observable
@MainActor
class LLMManager {
    private let modelId = "mlx-community/Qwen2.5-1.5B-Instruct-4bit"
    
    var isLoaded = false
    var isGenerating = false
    var status = "正在初始化 AI 引擎..."
    
    private var modelContainer: MLXLMCommon.ModelContainer?
    
    func loadModel() async {
        status = "正在准备 Qwen 2.5 1.5B..."
        do {
            let config = ModelConfiguration(id: modelId)
            modelContainer = try await LLMModelFactory.shared.loadContainer(configuration: config)
            isLoaded = true
            status = "✅ AI 引擎已就绪"
        } catch {
            isLoaded = false
            status = "❌ 加载失败: \(error.localizedDescription)"
        }
    }
    
    func generateResponse(text: String) async -> String {
        guard let modelContainer = modelContainer else {
            return "模型未就绪"
        }
        
        isGenerating = true
        defer { isGenerating = false }
        
        let systemPrompt = "你是一个乐于助人的 AI 助手。"
        
        let messages = [
            ["role": "system", "content": systemPrompt],
            ["role": "user", "content": text]
        ]
        
        do {
            let (inputIds, model, tokenizer) = try await modelContainer.perform { context in
                let ids = try context.tokenizer.applyChatTemplate(messages: messages)
                return (ids, context.model, context.tokenizer)
            }
            
            var fullOutput = ""
            _ = try await MLXLMCommon.generate(
                promptTokens: inputIds,
                parameters: MLXLMCommon.GenerateParameters(temperature: 0.7), 
                model: model,
                tokenizer: tokenizer
            ) { tokens in
                fullOutput = tokenizer.decode(tokens: tokens)
                return .more
            }
            
            return fullOutput
        } catch {
            return "出错了：\(error.localizedDescription)"
        }
    }
}
