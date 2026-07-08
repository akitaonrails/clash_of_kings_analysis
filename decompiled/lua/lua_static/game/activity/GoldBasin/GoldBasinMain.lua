-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-04 19:27:12

-- local autoManageClass = class("autoManageClass")

-- function autoManageClass:autoManageNode( node )
-- 	self.m_auto_manage_node__ = self.m_auto_manage_node__ or {}
-- 	table.insert(self.m_auto_manage_node__,node)
-- end

-- function autoManageClass:autoManageEvent( ev )
-- 	self.m_auto_event_arr__ = self.m_auto_event_arr__ or {}
-- 	table.insert(self.m_auto_event_arr__,ev)
-- end

local GoldBasinMain = class("GoldBasinMain", PopupBaseView,utils.getAutoManageClass())
local GolBasinFlySystem = class("GolBasinFlySystem",require("game.CommonPopup.GoldBoxView").GoldBoxFlySystem)

function GolBasinFlySystem:refreshCell()
    --MyPrint("GoldBoxFlySystem setData start")
    local posX = self.m_bg:getContentSize().width
	local nodesize = self.m_bg:getContentSize()
	self.contentNode = cc.Node:create()
    self.clipNode = CCClipNode:call("create",nodesize.width, nodesize.height)
    self.clipNode = tolua.cast(self.clipNode, "cc.Node")
    self.clipNode:setAnchorPoint(cc.p(0.5, 0.5))
    self.clipNode:setPosition(cc.p(0, 0))
    self.clipNode:addChild(self.contentNode)
	self.m_container:addChild(self.clipNode)
    for i,v in ipairs(self.m_dataList) do
		local noticeLabel = cc.Label:createWithSystemFont(getLang(v.dialog,v.para[1],v.para[2],v.para[3],v.para[4]), "Helvetica", 18, cc.size(0.0,0))
		noticeLabel:setPosition(cc.p(posX, 25))
		posX = posX + noticeLabel:getContentSize().width + 100
		noticeLabel:setAnchorPoint(cc.p(0, 0.5))
	    self.contentNode:addChild(noticeLabel)
    end
	local moveBy1 = cc.MoveBy:create(#self.m_dataList * 9, ccp(-posX, 0))
	local function callback() self:replaceNotice() end
	local funcall = cc.CallFunc:create(callback)
	local seq = cc.Sequence:create(moveBy1, funcall)
	local action = cc.RepeatForever:create(seq)
    self.contentNode:runAction(action)

	self.clipNode:setZOrder(999)
	self.contentNode:setZOrder(999)
end

function GoldBasinMain:ctor()
end
   

function GoldBasinMain:create(data)
    local view = GoldBasinMain.new()
    --cclog("GoldBasinMain:create %s",debug.traceback())
    Drequire("game.activity.GoldBasin.GoldBasinMain_ui"):create(view, 0)
    if view:initView(data) then return view end
end
function GoldBasinMain:onEnter()
	self:setTitleName(getLang("176882"))
	UIComponent:call("showPopupView", 4)
end

function GoldBasinMain:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function GoldBasinMain:onExit()
  
end

-- function GoldBasinMain:onCleanup()
-- 	--cclog("GoldBasinMain:onCleanup() %s",debug.traceback())
-- end

function GoldBasinMain:initView(data)
	utils.dump(data,"GoldBasinMain:initView,,,")
	self.m_data = data
	-- CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	CCLoadSprite:call("loadDynamicResourceByName", "GoldBasin_face")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
	-- CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
	self.dataController = DataController.GoldBasinControllerInst

	local itemInBasin = self.dataController:getItemInBasin()

	self.m_contentRootNames = {
		"game.activity.GoldBasin.GoldBasinNafu",
		"game.CommonPopup.commonRank.CommonRankView",
	}
	self.m_contentRoots = {}

	local contentNodes = {}
	local content_key = "m_content"
	for i=1,2 do
		table.insert(contentNodes,self.ui[content_key .. i])
	end
	self.m_contentRootParent = contentNodes


	local buttonTextArr = {
		{self.ui.m_switchBtn1,"176882"},
		{self.ui.m_switchBtn2,"176884"},
	}

	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end


	local td = self.m_data.paramObj
    local rankScoreLimit = td.globalRankScoreLimit

	local staticTextArr = {
		{self.ui.m_rankDesc,"176895",rankScoreLimit},
		-- {self.ui.m_leftTimeDesc,"164056"},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2],v[3]))
	end

	self.ui.m_rankDesc:setLocalZOrder(1)

	local isIpad = CCCommonUtilsForLua:isIosAndroidPad()
	local s_oy = isIpad and 0 or -15
	self.ui.m_switchNode:setPositionY(self.ui.m_switchNode:getPositionY() + s_oy)

	--[[
		set server data to ui
	]]
	local tc = utils.attachCDForLabel( self.ui.m_leftTime,tonumber(data.endTime)/1000,{{func=function (  )
		self:closeSelf()
	end}},1,nil,"164056",{noCallWhenDuration0=false})
	self:autoManageNode(tc)

	--cclog("time now is %s",utils.timeNow())
	self:onSwitch1Click()

	self:handleOpenRank()

	if data.noticeHistoryArray then
		local delay1 = cc.DelayTime:create(2)
		local function showNotices()
			self:showNotices()
		end
		local fun2 = cc.CallFunc:create(showNotices)
		local action = cc.Sequence:create(delay1, fun2)
	    self:runAction(action)	
	end
    return true
end

function GoldBasinMain:handleOpenRank(  )
	local isOpen,offsetY = self.dataController:getRandkOpenFlag()
	if not isOpen then
		self.ui.m_switchNode:setVisible(false)
		self.ui.m_boxLayout:setPositionY(self.ui.m_boxLayout:getPositionY() + offsetY)
	end
end

function GoldBasinMain:onSwitch1Click(pSender, event)
	self.ui.m_switchBtn1:setEnabled(false)
    self.ui.m_switchBtn2:setEnabled(true)
    self:toggleIdx(1)
end

function GoldBasinMain:onSwitch2Click(pSender, event)
	self.ui.m_switchBtn1:setEnabled(true)
    self.ui.m_switchBtn2:setEnabled(false)
    self:toggleIdx(2)
end

function GoldBasinMain:toggleIdx( switchIdx )
	for i,v in ipairs(self.m_contentRootParent) do
		v:setVisible(switchIdx == i)
	end

	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		local use_data = switchIdx == 1 and self.m_data or self:getRankParams()
		content_node = Drequire(self.m_contentRootNames[switchIdx]):create(use_data)
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentRootParent[switchIdx]:addChild(content_node)

		if switchIdx == 2 then
			local winSize = use_data.viewSize
			content_node:setPosition(cc.p(0, winSize.height - content_node:getContentSize().height))
		end
	end
end

function GoldBasinMain:getRankParams(  )
	local winSize = self.m_contentRootParent[2]:getContentSize()
	local params = {
		type = "treasure_bowl",
		viewType = 2,-- 全服
		viewSize = winSize,
		pageSize = 20,
		selfId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	}
	return params
end

function GoldBasinMain:showNotices(  )
	if self.m_data and self.m_data.noticeHistoryArray then
		local cell = GolBasinFlySystem.new()
		cell.refreshCell = GolBasinFlySystem.refreshCell
		if cell:init(self.m_data.noticeHistoryArray) then
			self.ui.node_flySystem:addChild(cell)
		end
	end
end

return GoldBasinMain