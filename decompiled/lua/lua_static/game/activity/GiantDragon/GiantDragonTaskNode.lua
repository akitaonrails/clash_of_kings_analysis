-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 组任务旗子

local GiantDragonTaskNode = class("GiantDragonTaskNode", cc.Layer)
function GiantDragonTaskNode:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonTaskNode.ccbi",0,viewSize,true,
    {'onBtnOpenTask'})
end

function GiantDragonTaskNode:onEnter()
    self:updateTimer()
end

function GiantDragonTaskNode:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function GiantDragonTaskNode:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

function GiantDragonTaskNode:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    local flagTxtTbl = self:getMgrIns():getGroupTxtTbl()
    self.ui.m_taskGourpTittle:setString(getLang(flagTxtTbl[idx][1]))
    self.ui.m_taskGourpName:setString(getLang(flagTxtTbl[idx][2]))

    local taskOpen = self:getMgrIns():checkGoupTaskOpen(idx)
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprFlag, not taskOpen)
    self.ui.m_btnOpen:setEnabled(taskOpen)

    local lineData = self:getMgrIns():getCurDataMem('lineData')
    if lineData and atoi(lineData.groupIndex) == idx and lineData.status == '0' then
        self.ui.m_desTxt:setString(getLang('52247042'))
    else
        self.ui.m_desTxt:setString('')
    end
    self.ui.m_redDot:setVisible(self:getMgrIns():checkGroupCanGetRwd(idx))
end

function GiantDragonTaskNode:onBtnOpenTask(pSender, event)
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    self.m_info.pareIns:toggleIdx(self.m_idx)
end

function GiantDragonTaskNode:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    if self:getMgrIns():checkGoupTaskOpen(self.m_idx) then
        return
    end
    -- 52246997=开启倒计时
    local openTime = getTimeStamp() + 60
    local curTime = getTimeStamp()
    local nodeData = self.m_info.nodeData
    local openTime = atoi(nodeData.groupOpenTime) / 1000
    self.timerId = XEvtTimer:createCounterTimer(openTime, function(last)
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
                self:getMgrIns():reqData()
            end
            self.ui.m_desTxt:setString('')
            self.ui.m_timeActTxt:setVisible(false)
        else
            self.ui.m_desTxt:setString(getLang('52246997') .. ":")
            self.ui.m_timeActTxt:setString(format_time(last))
        end
    end)
end

function GiantDragonTaskNode:refreshSelected(idx)
    self.ui.m_sprFlagSelect:setVisible(idx == self.m_idx)
end

return GiantDragonTaskNode
