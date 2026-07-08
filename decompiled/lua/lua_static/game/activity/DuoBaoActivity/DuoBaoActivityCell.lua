local DuoBaoActivityCell = class("DuoBaoActivityCell",
    function()
        return cc.Layer:create()
    end
)
DuoBaoActivityCell.__index = DuoBaoActivityCell

function DuoBaoActivityCell:create(info)
    local ret = DuoBaoActivityCell.new()
    Drequire("game.activity.DuoBaoActivity.DuoBaoActivityCell_ui"):create(ret)
    ret:initView(info)
    return ret
end

function DuoBaoActivityCell:initView(info)
    -- dump(info,"DuoBaoActivityCell:initView+++")
    if not info then 
        return
    end
    self.info = info
    self.actCtrl = info.actCtrl
    -- 176368=单个玩家每期开奖最多只能计入开奖上限进度60%的幸运值，即单个玩家每期最高中奖率为60%！\n超出的幸运值将 计入到后面的开奖期数中！活动结束，多余的幸运值不在保留！
    self.ui.m_desLabel1:setString(getLang("176394"))
    self.ui.m_titleLabel:setString(getLang("176345"))
    self.ui.m_desLabel2:setString(getLang("176396", self.actCtrl.nowRate))
    self.ui.m_desLabel3:setString(getLang("176397"))
end

function DuoBaoActivityCell:updateRewardView()
    -- dump(self.actCtrl,"DuoBaoActivityCell:updateRewardView+++")
    self.ui:setTableViewDataSource("m_tableViewReward", self.actCtrl.rewardsItemTbl)
end

function DuoBaoActivityCell:updateLiBaoView()
    -- dump(self.actCtrl,"DuoBaoActivityCell:updateLiBaoView+++")
    self.ui:setTableViewDataSource("m_tableViewLiBao", self.actCtrl.libaoScoresTbl)
end

function DuoBaoActivityCell:updatePro()
    local txt = getLang("176395",tostring(self.actCtrl.nowPt), tostring(self.actCtrl.destPt))  -- 176395 = 本服开奖进度：{0}/{1}
    self.ui.m_proLabel:setString(txt)
    local scaleX = self.actCtrl.nowPt / self.actCtrl.destPt
    if scaleX > 1 then 
        scaleX = 1 
    end
    self.ui.m_proSprite:setScaleX(scaleX)
end

function DuoBaoActivityCell:updateViewData()
    if not self.actCtrl then 
        return
    end
    self.ui.m_labelTurn:setString(getLang("176354",self.actCtrl.curTurn)) --176354=第{0}期
    self.ui.m_desLabel2:setString(getLang("176396", self.actCtrl.nowRate))
    self:updatePro()
    self:updateRewardView()
    self:updateLiBaoView()
end

function DuoBaoActivityCell:onDuoBaoDataBackMsg()
    self:updateViewData()
end

function DuoBaoActivityCell:onDuoBaoLiBaoTooMuchMsg()
    if not self.actCtrl.duoBaoLiBaoTooMuchTip or self.actCtrl.duoBaoLiBaoTooMuchTip == "" then 
        return
    end
    local params = {}
    params.title = getLang("102271")
    params.info =  self.actCtrl.duoBaoLiBaoTooMuchTip
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function DuoBaoActivityCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0)
    registerScriptObserver(self, self.onDuoBaoDataBackMsg, DuoBaoDataBackMsg)
    registerScriptObserver(self, self.onDuoBaoLiBaoTooMuchMsg, DuoBaoLiBaoTooMuchMsg)
    self.actCtrl:pullDuoBaoData()
end

function DuoBaoActivityCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, DuoBaoDataBackMsg)
    unregisterScriptObserver(self, DuoBaoLiBaoTooMuchMsg)
end

function DuoBaoActivityCell:update(dt)
    local obj = ActivityController:call("getInstance"):call("getActObj", "57273")
    if obj then
        local stageObj = obj:call("getCurActivityStageAndLeftTime")
        local case_cond = stageObj.curStage
        if (case_cond == ActivityStage.ActivityStage_Running) then
            self.ui.m_timeLabel:setString(obj:call("getGameTickStr"))
        else
            self.ui.m_timeLabel:setString(getLang("105801"))
        end
    else
        -- dump("error,update no activity 57273+++")
    end
end

function DuoBaoActivityCell:onHelpBtnClick()
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("176353") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return DuoBaoActivityCell