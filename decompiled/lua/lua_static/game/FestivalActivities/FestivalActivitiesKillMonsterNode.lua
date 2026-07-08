--极速杀怪
local FestivalActivitiesKillMonsterNode = class("FestivalActivitiesKillMonsterNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesKillMonsterNode_ui"


function FestivalActivitiesKillMonsterNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:reqData()
end

function FestivalActivitiesKillMonsterNode:create(actId, ccb_ui)
	local node = FestivalActivitiesKillMonsterNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesKillMonsterNode:initNode( )
	dump("override me")	
	return true
end

function FestivalActivitiesKillMonsterNode:initBase()
	self.killMonsterCtl = require("game.FestivalActivities.FestivalActivitiesKillMonsterController").getInstance()
	local node = Drequire("game.FestivalActivities.FestivalActivitiesKillMonsterCell"):create(self.actId)
	self.innerCell = node
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setAnchorPoint(0.5,1)
    scrollView:ignoreAnchorPointForPosition(false)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:addChild(node)
    self.ui.m_listNodeMain:addChild(scrollView)
    local contentSize = node:getContentSize()
    scrollView:setContentSize(contentSize)
    scrollView:setContentOffset(CCPoint(0, viewSize.height - contentSize.height))
    self.ui.m_listNode:addChild(scrollView)
end

function FestivalActivitiesKillMonsterNode:onEnter( )
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
	local function callback2(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:refreshUI()
		end
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_FESTIVAL_ACTIVITIES_REFRESH_DATA")
end

function FestivalActivitiesKillMonsterNode:onExit( )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_REFRESH_DATA")
end

function FestivalActivitiesKillMonsterNode:reqData()
	self.killMonsterCtl:reqData(self.actId)
end

function FestivalActivitiesKillMonsterNode:updateUI()
	dump("FestivalActivitiesKillMonsterNode:updateUI")
	self.innerCell:updateUI(self)
end

function FestivalActivitiesKillMonsterNode:refreshUI()
	self.innerCell:refreshUI()
end

function FestivalActivitiesKillMonsterNode:onClickGoto()
	PopupViewController:call("forceClearAll", true)
	if SceneController:call("getCurrentSceneId") ~= 11 then
		SceneController:call("gotoScene", 11)
	end
	local lua_path = "game.WorldMapView.FindResTileViewV4_41"
	local FindResTileView = Drequire(lua_path)
	local view = FindResTileView:create()
	PopupViewController:call("addPopupView", view)
end

return FestivalActivitiesKillMonsterNode