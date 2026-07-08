local FestivalActivitiesDiceNode = class("FestivalActivitiesDiceNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesDiceNode_ui"

function FestivalActivitiesDiceNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:reqData()
end

function FestivalActivitiesDiceNode:create(actId, ccb_ui)
	local node = FestivalActivitiesDiceNode.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesDiceNode:initNode()
	dump("override me")
	return true
end

function FestivalActivitiesDiceNode:initBase()
	self.diceCtl = require("game.FestivalActivities.FestivalActivitiesDiceController").getInstance()
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_gotoBtn, getLang("164952"))
	self.ui.m_descLabel:setString(getLang("550079"))
	--粒子
	local tblParticle = {
		{"shaizi_qizi1"},
		{"shaizi_qizi2"}
	}
	for i, v in ipairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setContentSize(999999, 9999999)
			if v[1] == "shaizi_qizi1" then
				self.ui.m_parNode1:addChild(particle)
			else
				self.ui.m_parNode2:addChild(particle)
			end
			particle:setPositionY(-70)
		end
	end
end

function FestivalActivitiesDiceNode:changeBg()
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()
		local bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
		self.ui.m_bgNode:addChild(bg)
	end
end

function FestivalActivitiesDiceNode:onEnter()
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesDiceNode:onExit( )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesDiceNode:reqData()
	self.diceCtl:reqData(self.actId)
end

function FestivalActivitiesDiceNode:updateUI()
	local data = self.diceCtl:getData(self.actId)
	if data.curRound then
		self.ui.m_list:removeAllChildren()
		local _scrollSize = self.ui.m_list:getContentSize()
		local _scrollView = cc.ScrollView:create()
		_scrollView:setViewSize(_scrollSize)
		_scrollView:setDirection(kCCScrollViewDirectionVertical)
		self.ui.m_list:addChild(_scrollView)

		local _node = Drequire("game.FestivalActivities.FestivalActivitiesDiceCell"):create(data.curRound)
		local _nodeHeight = _node:getContentSize().height
		_scrollView:addChild(_node)
		_scrollView:setContentSize(cc.size(_scrollSize.width, _nodeHeight))
		_scrollView:setContentOffset(cc.p(0, _scrollSize.height - _nodeHeight))
		_scrollView:setTouchEnabled(_scrollSize.height < _nodeHeight)
	end
end

function FestivalActivitiesDiceNode:onClickGoto()
	if isCrossServerNow() then
		LuaController:flyHint("", "", getLang("164891"))   --跨服状态,不能开启
		return
	end
	local view = Drequire("game.activity.KingdomWar.KingdomWarDiceView"):create(self.actId)
	PopupViewController:addPopupView(view)
end

--点击说明
function FestivalActivitiesDiceNode:onClickDesc()
	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    local now = getTimeStamp()
	local des = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc_info")
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(des))
	PopupViewController:call("addPopupView", view)
end

return FestivalActivitiesDiceNode