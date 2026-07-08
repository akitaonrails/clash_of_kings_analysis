--[[
    新内城舞台（云 / 事件 / 毒雾）网络层占位。
    协议未定：仅定义接口与约定字段，便于后续接 LuaCommand / 推送。

    建议服务端快照字段（示例）：
    - clouds_cleared:  { "1", "3", ... }  已消散的云节点 pos（与 luaxml_NewCity_CloudData.pos 一致）
    - events_done:     { "101", ... }     已完成交互的事件 pos
]]

local ImperialSceneStageNet = {}

-- 后续与后台对齐时改为真实 command 名
ImperialSceneStageNet.CMD_REQUEST_SNAPSHOT = "new_inner_city.stage.get"
ImperialSceneStageNet.CMD_SYNC_CLOUD = "new_inner_city.cloud.sync"
ImperialSceneStageNet.CMD_REPORT_EVENT = "new_inner_city.event.report"

--- 进入主城 / 需要全量刷新时调用（登录后进 ImperialScene 时由 StageManager 触发）
function ImperialSceneStageNet.requestFullState()
    -- TODO: 发送 CMD_REQUEST_SNAPSHOT，在 handleReceive 里调 ImperialSceneStageManager.getInstance():applyServerSnapshot(tbl)
end

--- 本地云状态变化时上报（消散、条件触发等）
---@param cloudsCleared table<string, boolean> 当前已消散的云 pos -> true
function ImperialSceneStageNet.syncCloudState(cloudsCleared)
    -- TODO: 序列化 cloudsCleared 发送 CMD_SYNC_CLOUD
end

--- 玩家在事件点完成交互（Spine 到位后业务确认时调用）
---@param eventPosKey string 事件 pos
---@param extra table|nil 扩展字段，如 reason、任务 id 等
function ImperialSceneStageNet.reportEventActivated(eventPosKey, extra)
    -- TODO: 发送 CMD_REPORT_EVENT，payload 含 eventPosKey 与 extra
end

--- 推送入口占位：协议就绪后由 Command 的 handleReceive 调用
---@param tbl table 见文件头快照说明
function ImperialSceneStageNet.onPushStageSnapshot(tbl)
    local mgr = require("game.ImperialScene.ImperialSceneStageManager").getInstance()
    if mgr.applyServerSnapshot then
        mgr:applyServerSnapshot(tbl or {})
    end
end

return ImperialSceneStageNet
