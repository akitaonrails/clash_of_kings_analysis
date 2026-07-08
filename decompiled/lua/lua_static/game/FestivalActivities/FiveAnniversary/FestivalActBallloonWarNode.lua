local FestivalActBallloonWarNode = class('FestivalActBallloonWarNode', cc.Node)

local default_ccb_ui = 'game.FestivalActivities.FiveAnniversary.FestivalActBallloonWarNode_ui'

function FestivalActBallloonWarNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName", "balloonWar_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
    ccb_ui = ccb_ui or default_ccb_ui
    Drequire(ccb_ui):create(self, 0)
	self.actId = actId
    self.controller = require('game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr').getInstance()
	self:initBase()
	self.controller:reqData(actId)
end

function FestivalActBallloonWarNode:create(actId, ccb_ui)
    local node = FestivalActBallloonWarNode.new(actId, ccb_ui)
    if node:initNode() then
        return node
    end
end

function FestivalActBallloonWarNode:initNode()
    return true
end

function FestivalActBallloonWarNode:initBase()
	self.actObj = ActivityController:call("getInstance"):call("getActObj", tostring(self.actId))
    if self.actObj  then
        self.actObj:loadActivityRes()       
    end
   
	self:changeBG()
end

function FestivalActBallloonWarNode:changeBG()
	--广告图
	local frame = self.actObj ~= nil and self.actObj:getAdFrame()  or nil
	local bg = nil
	if frame then		 
		bg = cc.Sprite:createWithSpriteFrame(frame)
		CCCommonUtilsForLua:setSpriteMaxSize(bg, 560, false)
		self.ui.m_bgNode:removeAllChildren()
		self.ui.m_bgNode:addChild(bg)
	end		
end

function FestivalActBallloonWarNode:refreshUI()
    local toolInfo = ToolController:call('getToolInfoForLua', 36000476)
    local cnt = toolInfo == nil and 0 or toolInfo:call('getCNT')
    self.ui.m_lbBalloonNum:setString( self.controller.itemNum )
    ---创建进度
    local progressBarSize = self.ui.m_progressNode:getContentSize()
    local viewWidth = progressBarSize.width - 60
    -- dump(self.controller.awards, 'self.controller.awards----')
    local view =
        createACommonProgressView(
        self.controller.awards,
        self.controller.pro,
        function(one)
            self.controller:reqReward(self.actId, one.index)
        end,
        viewWidth
    )
    if view then
        if self.progressView then
            self.ui.m_progressNode:removeChild(self.progressView)
        end
        view:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
        self.ui.m_progressNode:addChild(view)
        self.progressView = view
    end

    --刷新按钮

    self.ui.m_helpBtn:setVisible(self.controller.point > 0 and self.controller.pro < 100)
    self.ui.m_myBallBtn:setVisible(self.controller.point > 0 and self.controller.pro < 100)
    self.ui.m_setBtn:setVisible(self.controller.point == 0 or self.controller.pro == 100)
    if self.ui.m_setBtn:isVisible() then
        local desc = self.controller.pro == 100 and '670467' or '670466'
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_setBtn, getLang(desc))
    end

    self.ui.m_myBallBtn:setEnabled(self.controller.point > 0)
    self.ui.m_setBtn:setEnabled(self.controller.point == 0 or self.controller.pro == 100)
    -- 刷新两个奖励按钮
  
    self.ui.m_boxReward:setVisible(self.controller.resetAward and self.controller.resetAward  < 2 )      
    self.ui.m_lbPro:setString((self.controller.resetAward and self.controller.resetAward == 0) and "0/1" or "1/1")
    self.ui.m_itemReward:setVisible(self.controller.itemAwardTime ~= nil)
    self.ui.m_btnItemAward:setEnabled(self.controller.itemAwardTime and self.controller.itemAwardTime == 0)
    if self.controller.itemAwardTime and self.controller.itemAwardTime > getTimeStamp() then
        --显示倒计时
         if self.entry1 then
           self:getScheduler():unscheduleScriptEntry(self.entry1)
           self.entry1 = nil
        end   
       self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
       self:onUpdateTime(dt)
           end, 1, false))
       self:onUpdateTime(0)
    else
        self.ui.m_lbTime:setString(getLang("114213"))
        self.ui.m_btnItemAward:setEnabled(true)
    end 
    
end

function FestivalActBallloonWarNode:onUpdateTime(dt)
    local leftTime = self.controller.itemAwardTime - getTimeStamp()
    if leftTime > 0 then
        leftTime = self.controller.itemAwardTime - getTimeStamp()
        self.ui.m_lbTime:setString(CC_SECTOA(leftTime))
    else
       
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
        self.ui.m_lbTime:setString(getLang("114213"))        
        self.ui.m_btnItemAward:setEnabled(true)
    end
end
function FestivalActBallloonWarNode:onEnter()
    registerScriptObserver(self, self.refreshUI, 'FestivalActBalloonWarNode_refresh')    
end
function FestivalActBallloonWarNode:onExit()
    unregisterScriptObserver(self, 'FestivalActBalloonWarNode_refresh')
    if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
    end   
end
-- 点击信息
function FestivalActBallloonWarNode:onClickSetBall()
    self.ui.m_setBtn:setEnabled(false)
    if self.controller.point == 0 then
        self.controller:reqPlaceCmd(self.actId)
    else
        self.controller:reqResetCmd(self.actId)
    end
end

function FestivalActBallloonWarNode:onClickHelp()
    local view = Drequire('game.FestivalActivities.FiveAnniversary.FestivalActHelpView'):create()
    PopupViewController:call('addPopupView', view)
end

function FestivalActBallloonWarNode:onClickMyBall()
    if self.controller.point > 0 then
        self.ui.m_myBallBtn:setEnabled(false)
        CCCommonUtilsForLua.jumpToTarget(11, self.controller.point)
    end
end

function FestivalActBallloonWarNode:onClickBuyBtn()
    local view = Drequire('game.CommonPopup.ItemGetMethodView'):create('36000476')
    PopupViewController:call('addPopupView', view)
end

function FestivalActBallloonWarNode:onClickDetailBtn(...)
    local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang('670469'))
    PopupViewController:addPopupView(view)
end

function FestivalActBallloonWarNode:onClickResetAward()   
    if self.controller.resetAward < 1 then
        local data = {title = getLang("670705"),rewardId = self.controller.resetAwardId}       
        local view = Drequire('game.FestivalActivities.FestivalActRewardTip'):create(data)
        PopupViewController:addPopupView(view)
        return
    end
    self.ui.m_btnResetAward:setEnabled(false)    
    self.controller:reqGetAward("festivalview.share")
end

function FestivalActBallloonWarNode:onClickItemAward()
    self.ui.m_btnItemAward:setEnabled(false)
    self.controller:reqGetAward("festivalview.reward1")
end
return FestivalActBallloonWarNode
