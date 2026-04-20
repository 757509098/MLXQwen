import Foundation
import MLX
import MLXLLM
import MLXLMCommon
import SwiftUI

struct AuditResult: Codable {
    let is_violation: Bool
    let reason: String
    let category: String
}

@Observable
@MainActor
class LLMManager {
    var isLoaded = false
    var isGenerating = false
    var status = "正在准备审核引擎..."
    
    // 真实的容器位置，保留以防未来加载
    private var modelContainer: MLXLMCommon.ModelContainer?
    
    func loadModel() async {
        status = "模拟引擎就绪..."
        // 模拟一个延时
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        self.isLoaded = true
        self.status = "✅ 调试模式：审核就绪 (不联网模式)"
    }
    
    func checkViolation(text: String) async -> AuditResult {
        isGenerating = true
        // 模拟思考
        try? await Task.sleep(nanoseconds: 800_000_000)
        isGenerating = false
        
        // 模拟审核逻辑
        if text.contains("微信") || text.contains("加我") || text.contains("v:") {
            return AuditResult(is_violation: true, reason: "检测到引流关键词", category: "引流拦截")
        } else if text.contains("赌博") || text.contains("钱") {
            return AuditResult(is_violation: true, reason: "检测到敏感违法词汇", category: "安全拦截")
        } else {
            return AuditResult(is_violation: false, reason: "正常", category: "正常放行")
        }
    }
}
