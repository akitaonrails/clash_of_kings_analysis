
local FestivalActKingdomTransNode = class("FestivalActKingdomTransNode", cc.Node)
local default_ccb_ui = "game.FestivalActivities.FestivalActKingdomTransNode_ui"

function FestivalActKingdomTransNode:create(actId)
	local node = FestivalActKingdomTransNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActKingdomTransNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	CCLoadSprite:call("loadDynamicResourceByName", "HeroMainTheme_face")
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
    self:initBase()
end

function FestivalActKingdomTransNode:initBase()
    self.ctrl = require("game.FestivalActivities.FestivalActKingdomTransController").getInstance()
    self.ctrl:reqData(self.actId)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("650158"))

    self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para6")
	self.targetPoint = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1") or ""
    self.ui.m_descLabel:setString(getLang(self.desc))
    self:changeBg()
end

function FestivalActKingdomTransNode:changeBg()
	self.ui.m_bgNode:removeAllChildren()
    local bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
    bg:setScale(0.85)
	if self.bgPic and self.bgPic ~= "" then
		frame = CCLoadSprite:call("getSF", self.bgPic .. ".png")
        if frame then
            bg:setScale(1.0)
			bg:setSpriteFrame(frame)
        end
    end
    
    local size = bg:getContentSize()
    local clipNode = CCClipNode:call("create", 560, size.height)
    clipNode:setAnchorPoint(ccp(0.5, 0.5))
    self.ui.m_bgNode:addChild(clipNode)

    bg:setPosition(cc.p(280, size.height * 0.5))
    clipNode:addChild(bg)
end

function FestivalActKingdomTransNode:initNode()
	return true
end

function FestivalActKingdomTransNode:onEnter( )
    -- local function callback(ref)
	-- 	local tbl = dictToLuaTable(ref)
	-- 	if tbl.activityId == self.actId then
	-- 		self:updateUI()
	-- 	end
	-- end
	-- local handler = self:registerHandler(callback)
	-- CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActKingdomTransNode:onExit( )
    -- CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActKingdomTransNode:updateUI()
	local data = self.ctrl:getData(self.actId)
	if not data then
		return
	end
end

function FestivalActKingdomTransNode:onClickGoto()
	local pos = string.split(self.targetPoint,";")
	if #pos ~= 2 then
		return
	end
	local targetIndex =  WorldController:call("getIndexByPoint", ccp(pos[1], pos[2]))
	CCCommonUtilsForLua.jumpToTarget(11, targetIndex)	
end

return FestivalActKingdomTransNode