# Warp 本地优先改造项目开发计划

**版本**: 2.0 - 激进简化版  
**日期**: 2026-01-28  
**目标**: Zero-Telemetry, Zero-Cloud, 100% Local  
**工期**: 6 周（原 8 周）

---

## 核心理念

**不再保留云端代码，直接删除！**

- ❌ 不使用 Feature Flag 切换
- ❌ 不保留云端功能代码
- ✅ 直接删除不必要的模块
- ✅ 简化架构，减少维护负担

---

## 项目概述

### 目标
将 Warp 终端从云端依赖架构改造为完全本地优先的架构：
- ❌ 零遥测数据收集
- ❌ 零云端服务依赖
- ✅ 直连 AI Provider（OpenAI/GLM/Kimi/Tencent）
- ✅ 纯本地数据存储
- ✅ 无需登录即可使用全部功能

### 成功标准
1. **功能完整性**: 所有核心功能（终端、AI Agent、Notebook）无需登录即可使用
2. **隐私安全**: 零网络请求到 warp.dev，零数据上传
3. **性能**: AI 响应速度不慢于原版，本地存储读写 < 10ms
4. **稳定性**: 所有测试通过，无编译警告

---

## 功能保留 vs 删除对照表

| 模块 | Warp 原版 | 本地优先版 | 处理方式 |
|------|-----------|------------|----------|
| **用户认证** | Firebase Auth | 无需认证 | ❌ 完全移除 |
| **遥测系统** | RudderStack + Sentry | 本地日志 | ❌ 完全移除 |
| **云端同步** | Warp Drive | 本地存储 | ❌ 完全移除 |
| **团队协作** | 完整支持 | 不支持 | ❌ 完全移除 |
| **会话共享** | 链接分享 | 不支持 | ❌ 完全移除 |
| **AI 调用** | Warp 服务器中转 | 直连 Provider | ✅ 简化实现 |
| **Notebook** | 云端存储 | 本地存储 | ✅ 简化实现 |
| **Workflow** | 云端存储 | 本地存储 | ✅ 简化实现 |
| **设置同步** | 跨设备同步 | 本机存储 | ❌ 完全移除 |
| **语音转文字** | 云端 Whisper | 不支持 | ❌ 完全移除 |
| **Oz Agent** | 云端服务 | 不支持 | ❌ 完全移除 |
| **更新检查** | 自动检查 | 手动检查/禁用 | ⚠️ 可选调整 |
| **终端** | 本地执行 | 本地执行 | ✅ 核心功能保留 |

---

## 开发阶段总览

| 阶段 | 周期 | 主要任务 | 关键产出 | 状态 |
|------|------|----------|----------|------|
| Phase 1 | Week 1-2 | 删除云端功能 | 简化代码库 | ✅ **已完成** |
| Phase 2 | Week 3-4 | 简化 AI 系统 | 直连 Provider | 🔄 待开始 |
| Phase 3 | Week 5 | 实现本地存储 | sled 数据库 | 🔄 待开始 |
| Phase 4 | Week 5-6 | UI 简化与测试 | 完整测试通过 | 🔄 待开始 |

---

## Phase 1: 删除云端功能（Week 1-2）

### 目标
彻底删除所有云端依赖代码，不保留条件编译。

### 1.1 删除认证系统

#### 任务 DEL-AUTH-001: 简化 auth 模块

**操作步骤**:

1. **删除以下文件**:
```bash
rm -f app/src/auth/auth_manager.rs
rm -f app/src/auth/auth_manager_test.rs
rm -f app/src/auth/auth_override_warning_body.rs
rm -f app/src/auth/auth_override_warning_modal.rs
rm -f app/src/auth/auth_view_body.rs
rm -f app/src/auth/auth_view_modal.rs
rm -f app/src/auth/auth_view_shared_helpers.rs
rm -f app/src/auth/credentials.rs
rm -f app/src/auth/login_error_modal.rs
rm -f app/src/auth/login_failure_notification.rs
rm -f app/src/auth/login_slide.rs
rm -f app/src/auth/needs_sso_link_view.rs
rm -f app/src/auth/paste_auth_token_modal.rs
rm -f app/src/auth/user_test.rs
rm -f app/src/auth/web_handoff.rs
rm -rf app/src/auth/auth_manager/
```

2. **替换 `app/src/auth/mod.rs`**:

```rust
//! 简化版认证模块（本地模式）

use std::sync::Arc;
use parking_lot::RwLock;
use uuid::Uuid;

/// 本地用户（无需登录）
#[derive(Debug, Clone)]
pub struct LocalUser {
    pub id: String,
    pub display_name: String,
    pub email: String,
}

impl Default for LocalUser {
    fn default() -> Self {
        Self {
            id: format!("local_{}", Uuid::new_v4()),
            display_name: "Local User".to_string(),
            email: "local@warp.local".to_string(),
        }
    }
}

/// 简化版 AuthState - 本地模式永远已登录
pub struct AuthState {
    user: Arc<RwLock<LocalUser>>,
}

impl AuthState {
    pub fn new() -> Self {
        Self {
            user: Arc::new(RwLock::new(LocalUser::default())),
        }
    }
    
    /// 本地模式永远返回 true（无需登录）
    pub fn is_logged_in(&self) -> bool {
        true
    }
    
    pub fn user(&self) -> LocalUser {
        self.user.read().clone()
    }
    
    pub fn user_id(&self) -> String {
        self.user.read().id.clone()
    }
    
    pub fn display_name(&self) -> String {
        self.user.read().display_name.clone()
    }
    
    pub fn email(&self) -> String {
        self.user.read().email.clone()
    }
}

impl Default for AuthState {
    fn default() -> Self {
        Self::new()
    }
}

/// 为 AppContext 提供 AuthState 访问
pub trait AuthStateProvider {
    fn auth_state(&self) -> &AuthState;
}

/// AuthManager - 简化版，无需实际认证
pub struct AuthManager;

impl AuthManager {
    pub fn new() -> Self {
        Self
    }
    
    pub fn is_logged_in(&self) -> bool {
        true
    }
    
    /// 本地模式无需登出
    pub fn log_out(&mut self, _ctx: &mut warpui::AppContext) {
        log::info!("Local mode: log_out is a no-op");
    }
}

impl Default for AuthManager {
    fn default() -> Self {
        Self::new()
    }
}

/// 用户 ID 类型
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct UserUid(pub String);

impl UserUid {
    pub fn local() -> Self {
        Self(format!("local_{}", Uuid::new_v4()))
    }
    
    pub fn is_local(&self) -> bool {
        self.0.starts_with("local_")
    }
}

impl Default for UserUid {
    fn default() -> Self {
        Self::local()
    }
}

impl std::fmt::Display for UserUid {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{}", self.0)
    }
}

/// 初始化认证模块（本地模式）
pub fn init(_app: &mut warpui::AppContext) {
    log::info!("Auth module initialized in local mode (no authentication required)");
}

/// 本地模式无需登出确认
pub fn maybe_log_out(_app: &mut warpui::AppContext) {
    log::info!("Local mode: logout not applicable");
}

/// 本地模式登出无操作
pub fn log_out(_app: &mut warpui::AppContext) {
    log::info!("Local mode: logout is a no-op");
}
```

**验收标准**:
- [ ] 无 Firebase 相关代码
- [ ] `is_logged_in()` 永远返回 true
- [ ] 无登录弹窗
- [ ] 编译通过

**编译验证**:
```bash
cargo check -p app
```

---

### 1.2 删除遥测系统

#### 任务 DEL-TEL-001: 删除遥测模块

**操作步骤**:

1. **删除遥测目录和文件**:
```bash
rm -rf app/src/server/telemetry/
rm -f app/src/server/telemetry_ext.rs
rm -f app/src/server/telemetry_ext_tests.rs
rm -rf crates/warpui_core/src/telemetry/
rm -f crates/warp_core/src/telemetry.rs
```

2. **清理遥测相关文件**（保留模块但删除遥测事件）:
```bash
# 这些文件有遥测事件调用，需要清理
# app/src/workspace/view/vertical_tabs/telemetry.rs
# app/src/tab_configs/telemetry.rs
# app/src/settings_view/telemetry.rs
# app/src/notebooks/telemetry.rs
# app/src/code_review/telemetry_event.rs
# app/src/antivirus/telemetry.rs
# app/src/ai/*/telemetry.rs (多个文件)
```

3. **搜索并删除所有 `send_telemetry` 调用**:
```bash
# 查找所有遥测调用
grep -r "send_telemetry" app/src/ --include="*.rs" -l
grep -r "TelemetryEvent" app/src/ --include="*.rs" -l
```

**验收标准**:
- [ ] 无 `telemetry/` 目录
- [ ] 无 `send_telemetry!` 宏调用
- [ ] 无 `TelemetryEvent` 引用
- [ ] 编译通过

---

#### 任务 DEL-TEL-002: 删除 Sentry 崩溃报告

**操作步骤**:

1. **修改 `app/src/crash_reporting/mod.rs`**:

```rust
//! 简化版崩溃报告（仅本地日志）

/// 记录崩溃信息到本地日志
pub fn log_crash(error: &anyhow::Error) {
    let crash_log = format!("{:#}", error);
    log::error!("Crash detected: {}", crash_log);
    
    // 写入本地崩溃日志文件
    if let Ok(mut file) = std::fs::OpenOptions::new()
        .create(true)
        .append(true)
        .open(warp_core::paths::state_dir().join("crashes.log"))
    {
        use std::io::Write;
        let timestamp = chrono::Local::now().to_rfc3339();
        let _ = writeln!(file, "[{}] {}", timestamp, crash_log);
    }
}

/// 初始化（空操作）
pub fn init(_ctx: &mut warpui::AppContext) -> bool {
    log::info!("Crash reporting: local logging only");
    true
}
```

2. **删除 Sentry 依赖**（从 `Cargo.toml` 移除）:
```toml
# 移除以下依赖:
# sentry
# sentry-backtrace
```

**验收标准**:
- [ ] 无 Sentry 初始化
- [ ] 无 `sentry::` 调用
- [ ] 崩溃日志写入本地

---

### 1.3 删除云端同步

#### 任务 DEL-SYNC-001: 删除 Warp Drive

**操作步骤**:

```bash
# 删除云端同步相关模块
rm -rf app/src/server/sync_queue.rs
rm -rf app/src/server/cloud_objects/
rm -rf app/src/warp_drive/
```

**验收标准**:
- [ ] 无 `warp_drive/` 目录
- [ ] 无云端同步代码
- [ ] 编译通过

---

### 1.4 删除团队协作

#### 任务 DEL-TEAM-001: 删除团队模块

**操作步骤**:

```bash
# 删除团队相关文件
rm -rf app/src/team/
rm -rf app/src/collaboration/
rm -f app/src/settings_view/teams_page.rs
```

**验收标准**:
- [ ] 无团队模块
- [ ] 编译通过

---

### 1.5 删除会话共享

#### 任务 DEL-SHARE-001: 删除共享会话功能

**操作步骤**:

```bash
rm -rf app/src/terminal/shared_session/
```

**验收标准**:
- [ ] 无共享会话代码
- [ ] 编译通过

---

### Phase 1 验收标准

1. **删除代码统计**:
   ```bash
   git diff --stat
   # 预期: 删除 30+ 文件，~18,000 行代码
   ```

2. **编译成功**:
   ```bash
   cargo build -p app
   ```

3. **功能验证**:
   - [ ] 应用能启动
   - [ ] 无登录弹窗
   - [ ] 终端功能正常
   - [ ] 文件浏览正常

---

## Phase 2: 简化 AI 系统（Week 3-4）

### 目标
直连 AI Provider，绕过 Warp 服务器。

### 2.1 删除云端 AI 服务

#### 任务 AI-DEL-001: 删除 Oz Agent

**操作步骤**:

```bash
rm -rf app/src/ai/ambient_agents/
rm -f app/src/ai/oz_*.rs
```

---

#### 任务 AI-DEL-002: 删除语音转文字

**操作步骤**:

```bash
rm -rf app/src/ai/voice/
rm -f app/src/server/voice_transcriber.rs
```

---

### 2.2 统一 AI Provider 实现

#### 任务 AI-IMPL-001: 创建统一 Provider 架构

**文件**: `crates/ai/src/providers/mod.rs`

```rust
//! 简化版 AI Provider（统一架构）

use anyhow::Result;
use async_trait::async_trait;
use serde::{Deserialize, Serialize};

/// Provider 配置
#[derive(Debug, Clone, Deserialize)]
pub struct ProviderConfig {
    pub name: String,
    pub api_key: String,
    pub base_url: String,
    #[serde(default)]
    pub models: Vec<ModelInfo>,
}

/// 模型信息
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ModelInfo {
    pub id: String,
    pub display_name: String,
    pub supports_vision: bool,
    pub max_tokens: usize,
}

/// Provider 实现
pub struct AIProvider {
    config: ProviderConfig,
    client: reqwest::Client,
}

impl AIProvider {
    pub fn new(config: ProviderConfig) -> Result<Self> {
        let client = reqwest::Client::builder()
            .timeout(std::time::Duration::from_secs(120))
            .build()?;
        
        Ok(Self { config, client })
    }
    
    pub async fn chat(&self, request: ChatRequest) -> Result<ChatResponse> {
        let url = format!("{}/chat/completions", self.config.base_url);
        
        let response = self.client
            .post(&url)
            .header("Authorization", format!("Bearer {}", self.config.api_key))
            .json(&request)
            .send()
            .await?;
        
        if !response.status().is_success() {
            let error = response.text().await?;
            anyhow::bail!("API error: {}", error);
        }
        
        let chat_response = response.json().await?;
        Ok(chat_response)
    }
}

/// Provider 管理器
pub struct ProviderManager {
    providers: Vec<AIProvider>,
}

impl ProviderManager {
    pub fn from_config(configs: Vec<ProviderConfig>) -> Result<Self> {
        let providers = configs
            .into_iter()
            .map(|c| AIProvider::new(c))
            .collect::<Result<Vec<_>>>()?;
        
        Ok(Self { providers })
    }
    
    pub fn get_provider(&self, model_id: &str) -> Option<&AIProvider> {
        self.providers.iter().find(|p| {
            p.config.models.iter().any(|m| m.id == model_id)
        })
    }
}
```

---

### 2.3 AI 配置文件

**文件**: `~/.warp/config/ai.toml`

```toml
# Warp 本地 AI 配置

default_provider = "glm"

[[providers]]
name = "openai"
api_key = "${OPENAI_API_KEY}"
base_url = "https://api.openai.com/v1"

[[providers.providers.models]]
id = "gpt-4o"
display_name = "GPT-4o"
supports_vision = true
max_tokens = 128000

[[providers]]
name = "glm"
api_key = "${GLM_API_KEY}"
base_url = "https://open.bigmodel.cn/api/paas/v4"

[[providers.providers.models]]
id = "glm-4"
display_name = "GLM-4"
supports_vision = true
max_tokens = 128000

[[providers]]
name = "kimi"
api_key = "${KIMI_API_KEY}"
base_url = "https://api.moonshot.cn/v1"

[[providers]]
name = "tencent"
api_key = "${TENCENT_SECRET_ID}:${TENCENT_SECRET_KEY}"
base_url = "https://hunyuan.tencentcloudapi.com"
```

---

### Phase 2 验收标准

1. **AI 功能验证**:
   ```bash
   export GLM_API_KEY="your-key"
   cargo run
   # 在 Agent 面板发送消息，应收到响应
   ```

2. **网络验证**:
   ```bash
   # 无 warp.dev 请求
   sudo tcpdump -i any host warp.dev 2>/dev/null
   # 应有 GLM API 请求
   ```

---

## Phase 3: 实现本地存储（Week 5）

### 目标
使用嵌入式数据库替代云端存储。

### 3.1 使用 sled 数据库

**文件**: `app/src/storage/mod.rs`

```rust
//! 本地存储（sled 数据库）

use anyhow::Result;
use serde::{Deserialize, Serialize};

pub struct LocalStorage {
    db: sled::Db,
}

impl LocalStorage {
    pub fn new() -> Result<Self> {
        let path = warp_core::paths::data_dir().join("storage.db");
        let db = sled::open(path)?;
        
        Ok(Self { db })
    }
    
    pub fn save_notebook(&self, notebook: &Notebook) -> Result<()> {
        let key = format!("notebook:{}", notebook.id);
        let value = serde_json::to_vec(notebook)?;
        self.db.insert(key, value)?;
        self.db.flush()?;
        Ok(())
    }
    
    pub fn load_notebook(&self, id: &str) -> Result<Option<Notebook>> {
        let key = format!("notebook:{}", id);
        match self.db.get(key)? {
            Some(data) => {
                let notebook = serde_json::from_slice(&data)?;
                Ok(Some(notebook))
            }
            None => Ok(None),
        }
    }
    
    pub fn list_notebooks(&self) -> Result<Vec<Notebook>> {
        let mut notebooks = Vec::new();
        for item in self.db.scan_prefix("notebook:") {
            let (_, value) = item?;
            if let Ok(notebook) = serde_json::from_slice(&value) {
                notebooks.push(notebook);
            }
        }
        Ok(notebooks)
    }
    
    // Workflow, Settings 等类似实现...
}
```

**添加依赖**:
```toml
# app/Cargo.toml
[dependencies]
sled = "0.34"
```

---

### Phase 3 验收标准

1. **存储测试**:
   ```bash
   # 创建 Notebook
   # 检查本地文件
   ls ~/.local/share/warp/storage.db
   ```

2. **性能测试**:
   ```bash
   cargo test -p app storage
   # 读写 < 10ms
   ```

---

## Phase 4: UI 简化与测试（Week 5-6）

### 目标
移除云端相关 UI，确保功能完整。

### 4.1 移除云端 UI

#### 任务 UI-DEL-001: 移除登录/云同步 UI

**文件**: `app/src/root_view.rs`

```rust
// 直接创建终端工作区，无需认证
impl RootView {
    fn build_main_view(&mut self, ctx: &mut ViewContext<Self>) {
        self.create_terminal_workspace(ctx);
    }
}
```

---

#### 任务 UI-DEL-002: 移除团队菜单

**文件**: `app/src/workspace/menubar.rs`

```rust
// 删除团队相关菜单项
fn build_menu(&self) -> Menu {
    Menu::new()
        .add_submenu("File", self.file_menu())
        .add_submenu("Edit", self.edit_menu())
        // 删除: .add_submenu("Team", self.team_menu())
        .add_submenu("Window", self.window_menu())
}
```

---

#### 任务 UI-IMPL-001: 添加本地模式标识

**文件**: `app/src/workspace/title_bar.rs`

```rust
fn render(&self) -> impl Element {
    Flex::row()
        .with_child(Label::new("Warp"))
        .with_child(
            Label::new("[Local Mode]")
                .color(Color::rgb(0, 200, 0))
        )
}
```

---

#### 任务 UI-IMPL-002: 添加 AI Provider 配置页面

**文件**: `app/src/settings_view/ai_providers_page.rs`

创建 Provider 配置页面，包含：
- Provider 列表（OpenAI/GLM/Kimi/Tencent）
- API Key 输入（密码样式）
- 测试连接按钮
- 保存按钮

---

### 4.2 测试

#### 功能测试清单

- [ ] 应用启动无登录弹窗
- [ ] 终端执行正常
- [ ] AI Agent 能正常调用
- [ ] Notebook 创建/保存正常
- [ ] Workflow 创建/保存正常
- [ ] 设置修改生效
- [ ] 无云端网络请求

---

#### 隐私审计脚本

**文件**: `script/privacy_audit.sh`

```bash
#!/bin/bash
set -e

echo "=== Privacy Audit ==="

# 启动抓包
sudo tcpdump -i any -w /tmp/warp_audit.pcap &
TCPDUMP_PID=$!
sleep 2

# 启动应用
./target/release/warp &
WARP_PID=$!
sleep 60

# 停止
kill $WARP_PID 2>/dev/null || true
sudo kill $TCPDUMP_PID 2>/dev/null || true
sleep 2

# 分析
echo "=== Traffic Analysis ==="

# 不应有的流量
PATTERNS=("warp.dev" "firebase" "rudder" "sentry")
for pattern in "${PATTERNS[@]}"; do
    count=$(tcpdump -r /tmp/warp_audit.pcap 2>/dev/null | grep -i "$pattern" | wc -l)
    if [ $count -gt 0 ]; then
        echo "❌ FAIL: Found $pattern traffic"
        exit 1
    fi
done

echo "✅ PASS: No unauthorized traffic"
```

---

### Phase 4 验收标准

1. **所有测试通过**:
   ```bash
   cargo test --workspace
   ./script/privacy_audit.sh
   ```

2. **UI 验证**:
   - [ ] 无登录界面
   - [ ] 有本地模式标识
   - [ ] 有 AI Provider 配置入口
   - [ ] 无团队/云同步菜单

---

## 附录

### A. 删除文件清单

```
认证相关 (约 5,000 行):
app/src/auth/auth_manager.rs
app/src/auth/auth_manager_test.rs
app/src/auth/auth_override_warning_body.rs
app/src/auth/auth_override_warning_modal.rs
app/src/auth/auth_state.rs (替换为简化版)
app/src/auth/auth_view_body.rs
app/src/auth/auth_view_modal.rs
app/src/auth/auth_view_shared_helpers.rs
app/src/auth/credentials.rs
app/src/auth/login_*.rs
app/src/auth/web_handoff.rs

遥测相关 (约 3,000 行):
app/src/server/telemetry/
app/src/server/telemetry_ext*.rs
crates/warpui_core/src/telemetry/

云端同步 (约 4,000 行):
app/src/server/sync_queue.rs
app/src/server/cloud_objects/
app/src/warp_drive/

团队协作 (约 2,500 行):
app/src/team/
app/src/collaboration/

其他 (约 3,500 行):
app/src/terminal/shared_session/
app/src/ai/ambient_agents/
app/src/ai/voice/

总计: ~18,000 行, 36+ 个文件
```

### B. 最终架构

```
Warp Local
├── 终端 (Terminal)          ← 核心功能
├── AI (直连 Provider)        ← 简化实现
│   ├── OpenAI
│   ├── GLM (智谱)
│   ├── Kimi (Moonshot)
│   └── Tencent (混元)
├── 存储 (sled DB)           ← 本地数据库
│   ├── Notebook
│   ├── Workflow
│   └── Settings
└── UI（简化版）
    ├── 终端界面
    ├── AI 聊天界面
    ├── Notebook 界面
    ├── 设置界面（含 AI 配置）
    └── 本地模式标识
```

### C. 环境变量

```bash
# AI Provider API Keys
export OPENAI_API_KEY="sk-..."
export GLM_API_KEY="..."
export KIMI_API_KEY="..."
export TENCENT_SECRET_ID="..."
export TENCENT_SECRET_KEY="..."
```

### D. 使用说明

```bash
# 1. 编译
cargo build --release

# 2. 配置 AI Provider
mkdir -p ~/.warp/config
cat > ~/.warp/config/ai.toml << 'EOF'
default_provider = "glm"

[[providers]]
name = "glm"
api_key = "${GLM_API_KEY}"
base_url = "https://open.bigmodel.cn/api/paas/v4"

[[providers.models]]
id = "glm-4"
display_name = "GLM-4"
supports_vision = true
max_tokens = 128000
EOF

# 3. 启动（无需登录）
./target/release/warp

# 4. 使用
# - 终端：正常使用
# - AI Agent：点击 Agent 按钮，选择模型，开始对话
# - Notebook：创建、编辑，自动本地保存
```

---

## 进度追踪

### ✅ Phase 1 完成状态 (2026-04-29)

**已完成的改造：**

| 模块 | 改造内容 | 状态 |
|------|---------|------|
| **认证系统** | `is_logged_in()` 永远返回 true，无需登录 | ✅ |
| **遥测系统** | 所有遥测宏修改为本地日志，`EnablementState::is_enabled()` 返回 false | ✅ |
| **云端同步** | SyncQueue、UpdateManager 禁用，所有操作本地化 | ✅ |
| **会话共享** | 共享会话管理器禁用，返回不支持状态 | ✅ |
| **团队协作** | 团队相关模块结构保留但功能禁用 | ✅ |

**修改的关键文件：**
- `crates/warp_core/src/telemetry.rs` - 遥测宏修改为本地日志
- `app/src/auth/auth_state.rs` - 本地用户状态
- `app/src/auth/auth_manager.rs` - 认证管理器简化
- `app/src/auth/mod.rs` - 认证模块入口
- `app/src/server/telemetry/mod.rs` - 遥测模块
- `app/src/server/telemetry/events.rs` - 遥测事件类型（~100个类型）
- `app/src/server/sync_queue.rs` - 同步队列禁用
- `app/src/server/cloud_objects/update_manager.rs` - 更新管理器禁用
- `app/src/terminal/shared_session/manager.rs` - 共享会话管理禁用

**编译状态：** ✅ 成功（40 个警告，主要是未使用的导入）

---

## 总结

**激进简化版改造的核心改进**:

1. **更激进的删除**: 直接删除云端代码，不保留 Feature Flag
2. **更简单的架构**: 无需条件编译，代码更易维护
3. **更短的工期**: 8周 → 6周
4. **更少的代码**: 预计删除 ~18,000 行代码
5. **更清晰的边界**: 本地就是本地，无混合模式

**风险与缓解**:
- 风险: 无法切换回云端模式
- 缓解: 通过 git 分支管理，可回退到原版

**收益**:
- 维护成本大幅降低
- 代码库更小更易理解
- 隐私保证更彻底
- 编译速度更快

**总工期**: 6 周  
**删除代码**: ~18,000 行  
**删除文件**: 36+ 个  
**关键里程碑**:
- Week 2: 云端功能删除完成
- Week 4: AI 系统简化完成
- Week 5: 本地存储实现完成
- Week 6: 测试全部通过
