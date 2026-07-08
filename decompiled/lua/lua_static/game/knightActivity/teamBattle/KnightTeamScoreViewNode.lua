--@Description: 组队作战积分面板内容节点
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-08 14:22:45

local KnightTeamScoreViewNode = class("KnightTeamScoreViewNode",cc.Node)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

function KnightTeamScoreViewNode:ctor(ctl,viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"KnightTeamScoreViewNode.ccbi",0,viewSize,true,{"onClickBeganBtn","onClickChatBtn","onClickMarchBtn"})
    self:initNode(ctl)
end

function KnightTeamScoreViewNode:initNode(ctl)
    self.ctl = ctl
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_beganBtn, getLang("681943"))--681943=开始 
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_marchBtn, getLang("681982"))--681982=设置
    self.ui.m_marchBtn:setVisible(false)
    local iconName = self.ctl:getk1()
    if not string.isNilOrEmpty(iconName) then
        local sf = utils.getSafeSpriteFrame(iconName..".png","blankFrame.png")
        self.ui.m_typeIcon:setSpriteFrame(sf)
    end
end

function KnightTeamScoreViewNode:onEnter( )
    --effect
    local effectTbl = self.ctl:getMilitaryEffectData()
    if not table.isNilOrEmpty(effectTbl) then
        self:getEffectValue(effectTbl)
    end
    self:registerUpdate()    
    registerScriptObserver(self,self.refreshView,KnightActConstData.NOTIFI.updatePanelData)
end

function KnightTeamScoreViewNode:onExit( )
    self:unregisterUpdate()
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.updatePanelData)
end

function KnightTeamScoreViewNode:checkCityLv()
    local limitLv = self.ctl:getLimitCityLv()
    local mainCityLv = FunBuildController:call("getMainCityLv")
    return mainCityLv >= limitLv
end

function KnightTeamScoreViewNode:checkPower()
    local nowPower = self.ctl:getNowPower()
    local limitPower = self.ctl:getLimitPower()
    return nowPower >= limitPower
end

function KnightTeamScoreViewNode:checkEffect()
    local effectTbl = self.ctl:getMilitaryEffectData()
    local limitEffect = self.ctl:getLimitEffect() 
    local sum = 0
    for id,v in pairs(effectTbl) do 
        sum = sum + atoi(v.total)
    end
    return sum >= limitEffect
end

function KnightTeamScoreViewNode:refreshView( )
    local lessTimes = self.ctl:getBattleLimitTimes() - self.ctl:getBattleJoinTimes()
    self.ui.m_leftTimes:setString(getLang("681941",tostring(lessTimes))) -- 681941=剩余次数：{0}
    if self.ctl:isMatching() then
        self.ui.m_leftTimes:setString(getLang("682025"))
    end
    --effect
    local effectTbl = self.ctl:getMilitaryEffectData()
    if not table.isNilOrEmpty(effectTbl) then
        self:getEffectValue(effectTbl)
    end    
    self.ui.m_beganBtn:setEnabled(self.ctl:checkOpen())
    self.ui.m_marchBtn:setVisible(self.ctl:checkOpen() and self:checkCityLv())
end
--@desc:打开组队界面
function KnightTeamScoreViewNode:onClickBeganBtn( )
    if not self:checkCityLv() then
        --682105=主堡达{0}级后，可以参加3v3骑士对战
        local limitLv = self.ctl:getLimitCityLv()
        CCCommonUtilsForLua:call("flyHint","","",getLang("682105",limitLv))
        return
    end
    
    if self.ctl:getIsMaxKLevel() then
        local maxKLevel = self.ctl:getMaxKLevel()
        local maxKSubLevel = self.ctl:getMaxKSubLevel()
        local _, name = require("game.knightActivity.rank.KnightActRankController"):getInstance():getKnightIconAndTitle(maxKLevel, maxKSubLevel)
        CCCommonUtilsForLua:call("flyHint","","",getLang("682126", name))
        return
    end

    if not self:checkEffect() then
        --682119=攻防属性和超过{0}，才可以参加骑士对战
        local limitEffect = self.ctl:getLimitEffect()
        CCCommonUtilsForLua:call("flyHint","","",getLang("682119",limitEffect))
        return

    end

    if not self:checkPower() then
        --682103=总战力超过{0}，才可以参加骑士对战
        local limitPower = self.ctl:getLimitPower()
        CCCommonUtilsForLua:call("flyHint","","",getLang("682103",limitPower))
        return
    end

    --正在组队
    if self.ctl:isGrouping() then
        self.ctl:openTeamGroupView()
        return
    end
    --正在匹配中
    if self.ctl:isMatching() then
        self.ctl:openTeamGroupView()
        return
    end

    --正在战斗中
    if self.ctl:isFighting() then
        self.ctl:reqAndOpenBattleView()
        self.ui.m_beganBtn:setEnabled(false)
        return
    end
    
    if self.ctl:hasBattleTimes() then
        self.ctl:openTeamGroupView()
    end

    --战斗结束，次数用尽，未开启，已结束
end

function KnightTeamScoreViewNode:onClickChatBtn( )
    ChatController:call("openChatViewUI")  
end

function KnightTeamScoreViewNode:getEffectValue(effectTbl)
    local function createLbl(text)
        local label = cc.Label:createWithSystemFont(text, "Helvetica", 18, cc.size(0.0,0))   
        label:setColor(cc.c3b(204,188,137))
        label:setAnchorPoint(ccp(0,0.5))
        return label
    end
    
    self.ui.m_propsLblNode:removeAllChildren()
    local offset_y = -30
    local title = createLbl(getLang("682022"))--682022=上阵属性（请在匹配前完成调整）
    title:setPositionY(0)
    self.ui.m_propsLblNode:addChild(title)
    for id,v in pairs(effectTbl) do
        local value = v.total
        local name = CCCommonUtilsForLua:getPropByIdGroup("lordDetails",id,"name")
        local text = table.concat({getLang(name) , ": ",value})
        local lbl = createLbl(text)
        lbl:setPositionY(offset_y)
        offset_y  = offset_y - 30
        self.ui.m_propsLblNode:addChild(lbl)
    end
end

--注册定时器
function KnightTeamScoreViewNode:registerUpdate( )
    if self.m_entryId then
        self:unregisterUpdate()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0) 
end

--销毁定时器
function KnightTeamScoreViewNode:unregisterUpdate( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function KnightTeamScoreViewNode:update(dt)
    local lessTime = self.ctl:getEndTime() - getTimeStamp()
    if lessTime < 0 then
        self:unregisterUpdate()
        return
    end
    self.ui.m_timeLabel:setString(getLang("681942",CC_SECTOA(lessTime)))
end

function KnightTeamScoreViewNode:onClickMarchBtn()
    self.ctl:openMilitaryInfoView()
end

return KnightTeamScoreViewNode