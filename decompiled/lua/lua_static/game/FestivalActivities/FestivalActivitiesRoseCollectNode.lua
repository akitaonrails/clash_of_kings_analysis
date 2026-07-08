local FestivalActivitiesRoseCollectNode = class("FestivalActivitiesRoseCollectNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRoseCollectNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRoseCollectNode_v2_ui"
end
function FestivalActivitiesRoseCollectNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActivitiesRoseCollectNode:create(actId, ccb_ui)
	local node = FestivalActivitiesRoseCollectNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesRoseCollectNode:initNode( )
	dump("FestivalActivitiesRoseCollectNode:initNode ", self.actId)
	return true
end

function FestivalActivitiesRoseCollectNode:initBase()
	self.m_WomensDayRoseCtl = require("game.FestivalActivities.FestivalActivitiesWomensDayRoseController").getInstance()
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDonate3, getLang("9700106")) -- 9700106=去收集
	self.ui.txt_content:setString(getLang("9700104")) -- 9700104=活动期间，消灭怪物、采集资源、许愿均有一定几率获得玫瑰花
	self.ui.txt_title1:setString(getLang("9700105")) -- 9700105=西维亚女神收到的玫瑰花
end

function FestivalActivitiesRoseCollectNode:onEnter()
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
	self.m_WomensDayRoseCtl:reqData(self.actId) -- 请求数据
end

function FestivalActivitiesRoseCollectNode:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesRoseCollectNode:onTouchBegan(x, y)

end

function FestivalActivitiesRoseCollectNode:onTouchEnded(x, y)

end

function FestivalActivitiesRoseCollectNode:updateUI()
	Dprint("FestivalActivitiesRoseCollectNode:updateUI ")
	local data = self.m_WomensDayRoseCtl:getData(self.actId)
	if not data then
		return
	end

	--进度条
	if data.progressData and #data.progressData > 0 then
		dump(data.progressData, "data.progressData")
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data.progressData, 360)
		if view then
			self.ui.m_nodeProgress:removeAllChildren()
			self.ui.m_nodeProgress:addChild(view)
		end
		if data.progressData[1] and data.progressData[1].curPro then
			self.ui.txt_roseNum:setString(data.progressData[1].curPro)
		end
	end
end

function FestivalActivitiesRoseCollectNode:onDonateClick()
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	PopupViewController:call("addPopupView", ItemGetMethodView:create(214739))
end

--点击说明
function FestivalActivitiesRoseCollectNode:onClickDesc()
	local des = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc_info")
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(des))
	PopupViewController:call("addPopupView", view)
end

return FestivalActivitiesRoseCollectNode