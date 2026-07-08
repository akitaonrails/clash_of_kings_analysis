local FestivalActivitiesBankNode = class("FestivalActivitiesBankNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesBankNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesBankNode_v2_ui"
end
function FestivalActivitiesBankNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:reqData()
end

function FestivalActivitiesBankNode:create(actId, ccb_ui)
	local node = FestivalActivitiesBankNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

--请求界面数据
function FestivalActivitiesBankNode:reqData()
    dump(self.actId,"hxq self.actId is")
    self.bankDataCtl:reqData(self.actId)
end

function FestivalActivitiesBankNode:initNode( )
	dump("override me")
	return true
end

function FestivalActivitiesBankNode:initBase()
    self.bankDataCtl = require("game.FestivalActivities.FestivalActivitiesBankController").getInstance()
    --背景图片
    self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")

    self.ui.m_timeLabel:setString(getLang("4249983"))
    self.ui.m_introLabel:setString(getLang("4249984"))
    self:changeBg()
end

--替换配置背景图
function FestivalActivitiesBankNode:changeBg()
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()		
		local bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
		self.ui.m_bgNode:addChild(bg)
	end
end

function FestivalActivitiesBankNode:showFunc()
	dump("override me")
end

function FestivalActivitiesBankNode:onEnter()
	self:reqData()
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesBankNode:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

--获取服务器数据刷新
function FestivalActivitiesBankNode:updateUI()
	local tblData = self.bankDataCtl:getData(self.actId)
	self.ui:setTableViewDataSource("m_bankTable",tblData)
    self.ui.m_bankTable:setTouchEnabled(false)
end

return FestivalActivitiesBankNode
