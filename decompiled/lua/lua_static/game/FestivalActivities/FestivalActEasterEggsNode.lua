-- @Author: haoyanwei
-- @Date:   2020-03-26 16:27:39
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-04-07 17:19:03
--复活节彩蛋活动
local FestivalActEasterEggsCtr = require('game.FestivalActivities.FestivalActEasterEggsCtr')
local TopCell = Drequire('game.FestivalActivities.FestivalActEasterEggsCell1')
local BottomCell = Drequire('game.FestivalActivities.FestivalActEasterEggsCell2')
local FestivalActEasterEggsNode = class('FestivalActEasterEggsNode', cc.Node)
local default_ccb_ui = 'game.FestivalActivities.FestivalActEasterEggsNode_ui'

function FestivalActEasterEggsNode:create( actId, ccb_ui )
	CCLoadSprite:call("loadDynamicResourceByName","EasterEggs_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	local node = FestivalActEasterEggsNode.new()
	local _ccb_ui = ccb_ui or default_ccb_ui
	node.TopCell = TopCell
	node.BottomCell = BottomCell
	Drequire(_ccb_ui):create(node, 0)
	if node:initNode(actId) then
		return node
	end
end

function FestivalActEasterEggsNode:initNode( actId )
	self.m_actId = actId--活动id
	self.controller = FestivalActEasterEggsCtr:getInstance()
	self.controller:setActivityId(actId)

	--描述 para2
	local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "para2")
	self.ui.m_lblTips:setString(getLang(desc));
	return true
end

function FestivalActEasterEggsNode:initTop(  )
	-- 上边
	self.ui.m_listTop:removeAllChildren()
	local startX = 0
	local topNum = #self.eggarray
	for i = 1, topNum do
		local cell = self.ui.m_listTop:getChildByName('cell'..i)
		if not cell then
			cell = self.TopCell:create()
			self.ui.m_listTop:addChild(cell)
			cell:setPosition(ccp(startX, 0))
			startX = startX + cell:getContentSize().width
			cell:setName('cell'..i)
		end
		cell:refreshCell(self.eggarray[i], i)
	end
end

function FestivalActEasterEggsNode:initBottom(  )
	-- 下边 创建可滑动的
	if self.swBottom then
		return
	end
	local viewSize = self.ui.m_listBottom:getContentSize()
	self.swBottom = CCScrollView:create(viewSize)
    self.swBottom:setDirection(kCCScrollViewDirectionHorizontal)
    self.ui.m_listBottom:addChild(self.swBottom)
    local totalWidth = 0
    local bottomNum = #self.itemList
    for i=1,bottomNum do
    	local cell = self.BottomCell:create()
    	self.swBottom:addChild(cell)
    	cell:setPosition(ccp(totalWidth, 0))
    	totalWidth = totalWidth + cell:getContentSize().width
    	cell:refreshCell(self.itemList[i], i)
    	cell:setName('cell'..i)
    end
    if bottomNum<=3 then
    	self.swBottom:setTouchEnabled(false)
    end
    local contentSize = cc.size(totalWidth, viewSize.height)
	self.swBottom:setContentSize(contentSize)
	self.swBottom:setContentOffset(ccp(0, 0));
end

function FestivalActEasterEggsNode:refreshUI( dic )
	-- 收到消息
	if dic then
        local tbl = dictToLuaTable(dic)
		if tbl.activityId ~= self.m_actId then 
			return 
		end
    end
    local actData = self.controller:getActData()
	self.eggarray = actData.eggarray or {}--彩蛋列表
	self.itemList = self.controller:getItemsList()--道具列表
    self:initTop()
	self:initBottom()

	
	self.ui.m_sprRedHelp:setVisible(self.controller:isHelpListRed())
end

function FestivalActEasterEggsNode:showFunc(  )
	-- 变为可见的的时候调用
end

function FestivalActEasterEggsNode:onClickRules(  )
	-- 点击规则
	local data = {}
    data.title = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "para1")
    --data.title  = "190371|681675|681676|681677;681678;681679;681680"
    local config = self.controller:getActConfig()
    data.rewardIds = string.split(config.para3, ';')
    
    local view = Drequire("game.FestivalActivities.FestivalActVisiteSiteRewardView"):create(data)
    PopupViewController:addPopupView(view)
end

function FestivalActEasterEggsNode:onClickHelp(  )
	-- 点击帮助列表
	if self.controller:checkHaveAlliance() then
		local view = Drequire('game.FestivalActivities.FestivalActEasterEggsHelpView'):create()
		PopupViewController:addPopupView(view)
	end
end

function FestivalActEasterEggsNode:onHelpAlliance(  )
	-- 帮助盟友

	self.ui.m_sprRedHelp:setVisible(self.controller:isHelpListRed())

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(self.m_actId), "activityId")
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActEasterEggsNode:onPlaceEggs( dict )
	-- 放置彩蛋
	local index = dict:valueForKey("index"):intValue()
	local itemId = dict:valueForKey("itemId"):getCString()
	local itemIndex = 1
	for i, info in ipairs(self.itemList) do
		if info.itemId == itemId then
			itemIndex = i
			break
		end
	end
	local cellTop = self.ui.m_listTop:getChildByName('cell'..index)
	local cellBottom = self.swBottom:getContainer():getChildByName('cell'..itemIndex)
	if cellTop and cellBottom then
		local node2 = cellTop:getEggNode()
		local node1 = cellBottom:getEggNode()
		local x1,y1 = node1:getPosition()
		local startP = node1:getParent():convertToWorldSpace(ccp(x1, y1))
		startP = self:convertToNodeSpace(startP)
		local x2,y2 = node2:getPosition()
		local endP = node2:getParent():convertToWorldSpace(ccp(x2, y2))
		endP = self:convertToNodeSpace(endP)
		--播放动画
		local path = table.concat({'caidan_', itemId, '.png'}, '')
		local spr = CCLoadSprite:createSprite(path)
		self:addChild(spr)
		spr:setScale(0.5)
		spr:setPosition(startP)
		--重新请求一下活动
	    local actId = self.controller:getActivityId()
	    self.controller:reqData(actId)
		spr:runAction(cc.Sequence:create(cc.Spawn:create(cc.MoveTo:create(0.5, endP), cc.ScaleTo:create(0.5, 1)), cc.CallFunc:create(function ( ... )
		    spr:removeFromParent()
		end)))
	end
end

function FestivalActEasterEggsNode:onEnter( ... )
	registerScriptObserver(self,self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA")
	registerScriptObserver(self,self.onHelpAlliance, "MSG_HelpAlliance")
	registerScriptObserver(self,self.onPlaceEggs, "MSG_PlaceEggs")
	self.controller:reqData(self.m_actId)
end

function FestivalActEasterEggsNode:onExit( ... )
	unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	unregisterScriptObserver(self, "MSG_HelpAlliance")
	unregisterScriptObserver(self, "MSG_PlaceEggs")
end

return FestivalActEasterEggsNode
