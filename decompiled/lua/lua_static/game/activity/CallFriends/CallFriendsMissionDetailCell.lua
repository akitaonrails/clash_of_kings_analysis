local CallFriendsMissionDetailCell = class("CallFriendsMissionDetailCell", function()
    return cc.Layer:create()
end)


function CallFriendsMissionDetailCell:create()
    local ret = CallFriendsMissionDetailCell.new()
    Drequire("game.activity.CallFriends.CallFriendsMissionDetailCell_ui"):create(ret)
    return ret
end

function CallFriendsMissionDetailCell:refreshCell(info, idx)
    if self.friendUid == nil or self.friendUid == "" then
        self.friendUid = info.friendUid
    end
    self.missionId = info.taskId
    self.endStampKey = "CF_Remind_"..self.friendUid.."_"..self.missionId
    self.missionDialogId = CCCommonUtilsForLua:getPropByIdGroup("bind_tasks", tostring(self.missionId), "task_dialog")
    

    self.endTime = 0
    -- 任务描述及进度
    local missionTxt = getLang(tostring(self.missionDialogId))
    local missionProcess = "("..tostring(info.taskProcessNum).."/"..tostring(info.taskTargetNum)..")"
    self.ui.m_infoTTF:setString(missionTxt..missionProcess)
    self.ui.m_remindBtn:setEnabled(true)
    if info.taskProcessNum == info.taskTargetNum then
        self.isCompleted = true
        self.ui.m_remindBtn:setVisible(false)
        self.ui.m_completedLabel:setVisible(true)
        self.ui.m_timerTTF:setVisible(false)
    elseif tonumber(info.taskProcessNum) < tonumber(info.taskTargetNum) then
        self.isCompleted = false
        self.ui.m_remindBtn:setVisible(true)
        self.ui.m_completedLabel:setVisible(false)
        self.timeNow = getTimeStamp()
        self.endTime = tonumber(cc.UserDefault:getInstance():getStringForKey(self.endStampKey, "0")) or 0
        if tonumber(self.timeNow) < self.endTime then
            self.ui.m_remindBtn:setEnabled(false)
        end
    end
    self:refreshTimer()
end

function CallFriendsMissionDetailCell:refreshTimer(dt)
    if self.endTime == 0 then
        return
    end
    self.timeNow = self.timeNow + 1
    if tonumber(self.timeNow) >= tonumber(self.endTime) then
        self.ui.m_timerTTF:setVisible(false)
        if not self.isCompleted then
            self.ui.m_remindBtn:setEnabled(true)
        end
    else
        self.ui.m_timerTTF:setVisible(true)
        self.ui.m_timerTTF:setString(format_time(self.endTime - self.timeNow))
    end
end

function CallFriendsMissionDetailCell:onEnter()
    -- 任务完成说明
    self.ui.m_completedLabel:setString(getLang("9700362"))
    -- 提醒按钮文本
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_remindBtn, getLang("9700361"))

    -- 注册计时器
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:refreshTimer(dt) end, 1, false)
end

function CallFriendsMissionDetailCell:onExit()
    if self.m_entryId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function CallFriendsMissionDetailCell:onClickRemind()
    local shareDialog = "9700448"
    local extraJson = "{\"description\":{\"dialogExtra\":[{\"dialog\":\""..self.missionDialogId.."\",\"textColor\":\"0:0:255\",\"type\":2}],\"text\":".."\"9700448\""..",\"useDialog\":1},\"post\":500}"
    ChatController:call("singleChatSendMessageToUser", self.friendUid, extraJson, "888")

    -- 提醒按键进入CD
    self.timeNow = getTimeStamp()
    self.endTime = self.timeNow + 5 * 3600
    self.ui.m_remindBtn:setEnabled(false)
    self.ui.m_timerTTF:setVisible(true)
    cc.UserDefault:getInstance():setStringForKey(self.endStampKey, tostring(self.endTime))
    self:refreshTimer()

    --------打点内容 start------
    
    --------打点内容 end--------
end

return CallFriendsMissionDetailCell