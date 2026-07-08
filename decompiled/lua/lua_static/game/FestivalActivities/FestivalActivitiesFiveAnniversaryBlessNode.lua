local FestivalActivitiesFiveAnniversaryBlessNode = class("FestivalActivitiesFiveAnniversaryBlessNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesFiveAnniversaryBlessNode_ui"

local BattlefieldController = require('game.Battlefield.BattlefieldController')

function FestivalActivitiesFiveAnniversaryBlessNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.ctrl = require("game.FestivalActivities.FestivalActivitiesFiveAnniversaryBlessController").getInstance()
	self.actId = actId
	self.ctrl:reqData(self.actId)
	
end

function FestivalActivitiesFiveAnniversaryBlessNode:create(actId, ccb_ui)
	local node = FestivalActivitiesFiveAnniversaryBlessNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesFiveAnniversaryBlessNode:initNode( )
	dump("override me")
	
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnGo, getLang("106228"))
    self.ui.m_lblLeftTime:setString(getLang("660039", "00:00:00"))
    self.ui.m_lblNotActivity:setString(getLang("660040"))
    self.ui.m_lblTips1:setString(getLang("660036"))
	self.ui.m_lblTips2:setString(getLang("660037"))
	self.m_leftTime = 0
	
	return true
end

function FestivalActivitiesFiveAnniversaryBlessNode:onClickGo()
	LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")
end

function FestivalActivitiesFiveAnniversaryBlessNode:refreshUI()
	local items = self.ctrl:getData()
	self.data = items
	dump(items)

	self.m_leftTime = 0
	self.ctrl = require("game.FestivalActivities.FestivalActivitiesFiveAnniversaryBlessController").getInstance()
	self.isAct = items.isAct
	if self.isAct == "0" then
		self.ui.m_nodeNotActivity:setVisible(true)
		self.ui.m_nodeActivity:setVisible(false)
	else
		self.ui.m_nodeNotActivity:setVisible(false)
		self.ui.m_nodeActivity:setVisible(true)
		if items.time then
			self.m_leftTime = tonumber(items.time)/1000
		end
	end

	local infoNode = cc.Node:create()
	infoNode:setAnchorPoint(0, 0)

	local configData = self.ctrl:getXMLConfigData()

	local curY = 0
	if items.effectObject then
		local i = 0
		local textHeight = 30
		for k, v in pairs(items.effectObject) do
			local lblInfo = cc.LabelTTF:create()
			lblInfo:setColor(cc.c3b(255, 255, 255))
			lblInfo:setFontSize(18)
			lblInfo:setAnchorPoint(0, 0)
			lblInfo:setPosition(0, i * textHeight)
			lblInfo:setDimensions(cc.size(540, 0))
			lblInfo:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
			lblInfo:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_BOTTOM)
			lblInfo:setString("")
			if configData then
				for k1, v1 in pairs(configData) do
					if v1.buff_effectId == k then
						lblInfo:setString(getLang(v1.buff_des, v))
						break
					end
				end
			end
			curY = curY + textHeight
			infoNode:addChild(lblInfo)
			i = i+1
		end
	end

	infoNode:setContentSize(self.ui.m_nodeAttr:getContentSize().width, curY)

	self.ui.m_nodeAttr:removeAllChildren()
	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_nodeAttr:getContentSize())
    scrollView:setPosition(cc.p(0, 0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	scrollView:addChild(infoNode)
    self.ui.m_nodeAttr:addChild(scrollView);
    
    scrollView:setContentSize(CCSize(self.ui.m_nodeAttr:getContentSize().width, curY))
    scrollView:setContentOffset(CCPoint(0, self.ui.m_nodeAttr:getContentSize().height - curY))
end

function FestivalActivitiesFiveAnniversaryBlessNode:onEnter()
	self:onEnterFrame(0)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
    end, 1, false))
	registerScriptObserver(self, self.refreshUI, "FestivalActivitiesBless_refresh")
end

function FestivalActivitiesFiveAnniversaryBlessNode:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "FestivalActivitiesBless_refresh")
end

function FestivalActivitiesFiveAnniversaryBlessNode:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - 1
		self.ui.m_lblLeftTime:setString(getLang("660039", CC_SECTOA(self.m_leftTime)))
	else
		self.isAct = "0"
		self.ui.m_nodeNotActivity:setVisible(true)
		self.ui.m_nodeActivity:setVisible(false)
    end
end

return FestivalActivitiesFiveAnniversaryBlessNode
