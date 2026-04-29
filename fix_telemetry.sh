#!/bin/bash
# 批量修复 TelemetryEvent 调用
# 此脚本将常见的 TelemetryEvent::VariantName 模式替换为构造函数调用

cd /Users/krabswang/Personal/warp/app/src

# 修复简单事件（无参数）
echo "修复简单事件..."
find . -name "*.rs" -exec sed -i '' \
    -e 's/TelemetryEvent::FileGlobToolSucceeded/TelemetryEvent::file_glob_tool_succeeded()/g' \
    -e 's/TelemetryEvent::GrepToolSucceeded/TelemetryEvent::grep_tool_succeeded()/g' \
    -e 's/TelemetryEvent::FileReadToolSucceeded/TelemetryEvent::file_read_tool_succeeded()/g' \
    -e 's/TelemetryEvent::TerminalReadToolSucceeded/TelemetryEvent::terminal_read_tool_succeeded()/g' \
    -e 's/TelemetryEvent::FileWriteToolSucceeded/TelemetryEvent::file_write_tool_succeeded()/g' \
    -e 's/TelemetryEvent::FileEditToolSucceeded/TelemetryEvent::file_edit_tool_succeeded()/g' \
    -e 's/TelemetryEvent::FileDeleteToolSucceeded/TelemetryEvent::file_delete_tool_succeeded()/g' \
    -e 's/TelemetryEvent::FileCreateToolSucceeded/TelemetryEvent::file_create_tool_succeeded()/g' \
    -e 's/TelemetryEvent::LSToolSucceeded/TelemetryEvent::ls_tool_succeeded()/g' \
    -e 's/TelemetryEvent::FileSearchToolSucceeded/TelemetryEvent::file_search_tool_succeeded()/g' \
    -e 's/TelemetryEvent::CompletionToolSucceeded/TelemetryEvent::completion_tool_succeeded()/g' \
    -e 's/TelemetryEvent::ComputerUseCancelled/TelemetryEvent::computer_use_cancelled()/g' \
    {} +

echo "简单事件修复完成"

# 注意：带参数的事件需要手动修复，因为参数映射较复杂
echo ""
echo "警告：以下事件需要手动修复（带参数）："
echo "- TelemetryEvent::ComputerUseApproved { ... }"
echo "- TelemetryEvent::SearchCodebaseRequested { ... }"
echo "- TelemetryEvent::SearchCodebaseRepoUnavailable { ... }"
echo "- TelemetryEvent::AgentModeError { ... }"
echo "- 以及其他带有 {} 参数的事件"
