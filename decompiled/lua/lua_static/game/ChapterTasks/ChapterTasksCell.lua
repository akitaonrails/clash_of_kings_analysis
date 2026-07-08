--[[
    ChapterTasks 任务单元格
    state=0: 未完成，可跳转
    state=1: 可领奖，点击整格领取
    state=2: 已领奖，仅展示完成态
]]
local ChapterTasksCell = class("ChapterTasksCell", function()
    return cc.Layer:create()
end)

ChapterTasksCell.__index = ChapterTasksCell
local ChapterTasksMgr = require("game.ChapterTasks.ChapterTasksMgr")

-- 创建 cell，并注册整格点击事件。
function ChapterTasksCell:create()
    local cell = ChapterTasksCell.new()
    cell.m_isRequestingReward = false
    Drequire("game.ChapterTasks.ChapterTasksCell_ui"):create(cell, 1)
    cell:initTouch()
    return cell
end

-- state=1 不是点按钮，而是点整格领取，所以这里给整层加触摸。
function ChapterTasksCell:initTouch()
    local function onTouch(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end

    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)
end

-- 刷新单元格表现，所有 UI 显示都以任务状态为准。
function ChapterTasksCell:refreshCell(info, idx, tab)
    self.v_info = info or {}
    self.v_idx = idx or 0
    self.v_tableView = tab
    self.m_isRequestingReward = false

    local desc = _lang_4(self.v_info.desc, tostring(self.v_info.target), tostring(self.v_info.para1), tostring(self.v_info.para2), tostring(self.v_info.para3))
    local process = tonumber(self.v_info.process) or 0
    local target = tonumber(self.v_info.target) or 0
    local state = tonumber(self.v_info.state) or ChapterTasksMgr.TASK_STATE_LOCKED
    local showProgress = state ~= ChapterTasksMgr.TASK_STATE_REWARDED and target > 0

    if self.ui.m_lblText then
        self.ui.m_lblText:setString(desc)
    end
    if self.ui.m_spr9Bg1 then
        self.ui.m_spr9Bg1:setVisible(state == ChapterTasksMgr.TASK_STATE_LOCKED or state == ChapterTasksMgr.TASK_STATE_REWARDED)
    end
    if self.ui.m_spr9Bg2 then
        self.ui.m_spr9Bg2:setVisible(state == ChapterTasksMgr.TASK_STATE_CAN_REWARD)
    end
    if self.ui.m_sprCompleted then
        self.ui.m_sprCompleted:setVisible(state == ChapterTasksMgr.TASK_STATE_REWARDED)
    end
    if self.ui.m_btnGo then
        self.ui.m_btnGo:setVisible(true)
        self.ui.m_btnGo:setEnabled(state == ChapterTasksMgr.TASK_STATE_LOCKED)
    end

    self.ui.m_nodeGo:setVisible(state ~= ChapterTasksMgr.TASK_STATE_REWARDED)

    if self.ui.m_lblNum then
        if showProgress then
            self.ui.m_lblNum:setVisible(true)
            self.ui.m_lblNum:setString(string.format("%d/%d", math.min(process, target), target))
        else
            self.ui.m_lblNum:setVisible(false)
            self.ui.m_lblNum:setString("")
        end
    end
end

-- 未完成态和可领奖态都响应整格点击，避免和 tableView 滑动冲突。
function ChapterTasksCell:onTouchBegan(x, y)
    local state = tonumber(self.v_info and self.v_info.state) or ChapterTasksMgr.TASK_STATE_LOCKED
    self.m_touchStartPt = cc.p(x, y)

    if state ~= ChapterTasksMgr.TASK_STATE_LOCKED and state ~= ChapterTasksMgr.TASK_STATE_CAN_REWARD then
        return false
    end

    local touchNode = self.ui.m_spr9Bg2 or self.ui.m_spr9Bg1
    if nil == touchNode then
        return false
    end

    if touchInside(touchNode, x, y) == false then
        return false
    end

    if self.v_tableView and touchInside(self.v_tableView, x, y) == false then
        return false
    end

    return true
end

function ChapterTasksCell:onTouchMoved(x, y)
end

-- 点击抬起后再次确认命中区域，再按状态触发跳转或领奖逻辑。
function ChapterTasksCell:onTouchEnded(x, y)
    local state = tonumber(self.v_info and self.v_info.state) or ChapterTasksMgr.TASK_STATE_LOCKED
    if nil == self.m_touchStartPt then
        return
    end
    if state ~= ChapterTasksMgr.TASK_STATE_LOCKED and state ~= ChapterTasksMgr.TASK_STATE_CAN_REWARD then
        return
    end

    if cc.pGetDistance(self.m_touchStartPt, cc.p(x, y)) > 10 then
        return
    end

    local touchNode = self.ui.m_spr9Bg2 or self.ui.m_spr9Bg1
    if nil ~= touchNode and touchInside(touchNode, x, y) then
        if state == ChapterTasksMgr.TASK_STATE_LOCKED then
            self:onBtnGoClick()
        else
            self:onRewardCellClick()
        end
    end
end

-- state=1 时通过管理器发领奖协议，避免 cell 直接耦合命令细节。
function ChapterTasksCell:onRewardCellClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self.m_isRequestingReward or string.isNilOrEmpty(self.v_info and self.v_info.taskId) then
        return
    end

    local taskId = tostring(self.v_info and self.v_info.taskId or "")
    local endGuide = self.v_info and self.v_info.end_guide
    Dprint("[CTG] onRewardCellClick taskId=" .. taskId .. " end_guide=" .. tostring(endGuide))

    self.m_isRequestingReward = true
    local mgr = ChapterTasksMgr.getInstance()
    if mgr:requestTaskReward(self.v_info) == false then
        self.m_isRequestingReward = false
    end
end

-- 未完成态走通用 Lua 跳转入口，保持和其它 go_type/go 配置一致。
function ChapterTasksCell:onBtnGoClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local state = tonumber(self.v_info and self.v_info.state) or ChapterTasksMgr.TASK_STATE_LOCKED
    if state ~= ChapterTasksMgr.TASK_STATE_LOCKED then
        return
    end

    local taskId = tostring(self.v_info and self.v_info.taskId or "")
    local guideKey = self.v_info and self.v_info.guide
    Dprint("[CTG] onBtnGoClick taskId=" .. taskId .. " guide=" .. tostring(guideKey))

    if not string.isNilOrEmpty(guideKey) then
        Dprint("[CTG] onBtnGoClick -> push guide=" .. guideKey)
        PopupViewController:call("removeAllPopupView")
        LuaScriptGuideController:getInstance():push(guideKey)
        return
    end

    local go_type = self.v_info and self.v_info.go_type or ""
    local go = self.v_info and self.v_info.go or ""
    Dprint("[CTG] onBtnGoClick -> no guide, jumpToTarget go_type=" .. tostring(go_type) .. " go=" .. tostring(go))
    if string.isNilOrEmpty(tostring(go_type or "")) then
        return
    end

    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(go_type, go)
end

return ChapterTasksCell
