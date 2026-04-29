//! AI Action Identifiers
//! 
//! This module provides identifiers for AI actions to support telemetry.

use serde::{Deserialize, Serialize};

/// Identifies an AI action for telemetry purposes
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct AIActionIdentifiers {
    pub conversation_id: crate::ai::agent::conversation::AIConversationId,
    pub action_id: crate::ai::agent::AIAgentActionId,
}