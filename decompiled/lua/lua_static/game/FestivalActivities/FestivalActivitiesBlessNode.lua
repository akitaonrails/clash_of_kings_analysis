local FestivalActivitiesBlessNode = class("FestivalActivitiesBlessNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesBlessNode_ui"

function FestivalActivitiesBlessNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
    self.actId = actId
    self:initBase()
    self:reqData()
    self.m_clickTime = 0
end

function FestivalActivitiesBlessNode:create(actId, ccb_ui)
	local node = FestivalActivitiesBlessNode.new(actId, ccb_ui)
	if node:initNode() then
		return node
	end
end

function FestivalActivitiesBlessNode:initNode( )
	dump("override me")
	return true
end

function FestivalActivitiesBlessNode:initBase()
end

function FestivalActivitiesBlessNode:onEnter()
	local function callback()
		self:updateUI()
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_SAKURA_ACTIVITIES_DATA")
end

function FestivalActivitiesBlessNode:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_SAKURA_ACTIVITIES_DATA")
end

function FestivalActivitiesBlessNode:onTouchBegan(x, y)
end

function FestivalActivitiesBlessNode:onTouchEnded(x, y)
end

function FestivalActivitiesBlessNode:updateUI()
end

function FestivalActivitiesBlessNode:onClickGive()
end

function FestivalActivitiesBlessNode:onClickBless()
end

function FestivalActivitiesBlessNode:onClickTree()
end

function FestivalActivitiesBlessNode:onClickHua()
end

return FestivalActivitiesBlessNode
