-- 周年庆阶段任务-获取途径cell
local StageTaskNAMethodCell = class("StageTaskNAMethodCell", cc.TableViewCell)

function StageTaskNAMethodCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"StageTaskNAMethodCell.ccbi",0,nil,true,{'onClickBtnGo'})
    self:initCell()
end

function StageTaskNAMethodCell:initCell()
end

function StageTaskNAMethodCell:refreshCell( info, idx )
    self.m_data = info
    local cfg = info.cfg
    for i=1, 2 do
        self.ui["m_node"..i]:setVisible(tonumber(info.type) == i)
    end
    local str = getLang(info.desc)
    if info.type == "1" then
        if info.color then
            self.ui.m_lbDesc1:setColor(info.color)
        end
    elseif info.type == "2" then
        local targetParam = info.targetParam
        if info.targetParam then
            local arr = string.split(info.targetParam,";")
            targetParam = arr[2]
        end
        str = cfg and getLang(cfg.desc,info.target,targetParam) or ""
        local scoreStr = info.pointsReward and getLang("165224",atoi(info.pointsReward)) or ""
        self.ui.m_lbScore:setString(scoreStr)
        self.ui.m_goBtn:setVisible(info.canGo == true)
    end
    self.ui["m_lbDesc"..info.type]:setString(str)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goBtn, getLang("106228"))
end

function StageTaskNAMethodCell:onClickBtnGo()
    local cfg = self.m_data.cfg
    if not cfg then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    if cfg.isJumpUI == "1" then
        CCSafeNotificationCenter:postNotification("msg_close_stageTaskNAMethod")
    else
        PopupViewController:call("removeAllPopupView")
    end
    CCCommonUtilsForLua.jumpToTarget(cfg.go_type, cfg.task_go)
end

function StageTaskNAMethodCell:onEnter()
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
    end, 1, false))
    self:updateTime(0)
end

function StageTaskNAMethodCell:onExit()
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
end

function StageTaskNAMethodCell:updateTime(dt)
    local stageData = self.m_data.data
    local startTime = stageData and atoi(stageData.startTime)/1000 or 0
    local now = getTimeStamp()
    if startTime > now then
        self.ui.m_lbDesc1:setString(getLang(self.m_data.desc,format_time(startTime - now)))
    else
        self.ui.m_lbDesc1:setString(getLang(self.m_data.desc))
        self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

return StageTaskNAMethodCell