local FavorabilityNode = class("FavorabilityNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.Favorability.FavorabilityNode_v2_ui"

function FavorabilityNode:create(actId)
	local node = FavorabilityNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FavorabilityNode:ctor(actId, ccb_ui)
    ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
    self:initBase()
end

function FavorabilityNode:initBase()
    self.ctrl = require("game.FestivalActivities.Favorability.FavorabilityController").getInstance()
    self.ctrl:reqData()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("650158"))

    self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
    self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para6")
    -- self.ui.m_descLabel:setString(getLang(self.desc))

    self.ui.m_dialogNode:removeAllChildren()

	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_dialogNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_dialogNode:addChild(scrollView)

    local msgLabel = cc.Label:createWithSystemFont(getLang(self.desc), "Helvetica", 18, cc.size(viewSize.width,0)) 
    msgLabel:setColor(cc.c3b(236, 220, 170))
    msgLabel:setAnchorPoint(cc.p(0, 0))
    scrollView:addChild(msgLabel)
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight))
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))

    self:changeBg()
end

function FavorabilityNode:changeBg()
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

function FavorabilityNode:initNode()
	return true
end

function FavorabilityNode:onEnter( )
    -- local function callback(ref)
	-- 	local tbl = dictToLuaTable(ref)
	-- 	if tbl.activityId == self.actId then
	-- 		self:updateUI()
	-- 	end
	-- end
	-- local handler = self:registerHandler(callback)
	-- CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FavorabilityNode:onExit( )
    -- CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FavorabilityNode:updateUI()
	local data = self.ctrl:getData(self.actId)
	if not data then
		return
	end
end

function FavorabilityNode:onClickGoto()
 

    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")
    local npc_position_longyi = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "npc_position_longyi") or ""
    local npc_position_weijing =CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "npc_position_weijing") or ""
    local npc_position_dahe = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "npc_position_dahe")  or ""
    local npc_position_huaxia = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "npc_position_huaxia") or ""

   
     local posStr = ""

    

     local RACE_TYPE = CCCommonUtilsForLua:call("RACETYPE")
        if RACE_TYPE == RACE_TYPE_LONG_YI  then
          posStr = npc_position_longyi
        elseif RACE_TYPE == RACE_TYPE_WEI_JING  then
          posStr = npc_position_weijing
        elseif RACE_TYPE == RACE_TYPE_DA_HE then
          posStr = npc_position_dahe
        elseif RACE_TYPE == RACE_TYPE_HUA_XIA then
           posStr = npc_position_huaxia
        end
        local currentSceneId = SceneController:call("getCurrentSceneId")
        if posStr == "" or currentSceneId ~= SCENE_ID_MAIN then
          CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
          local view = Drequire("game.FestivalActivities.Favorability.FavorabilityMainView"):create(self.actId)
           PopupViewController:addPopupInView(view)
           return
        end
     local point = string.split(posStr,",")
     if currentSceneId == SCENE_ID_MAIN then
        local scene = ImperialScene:call("getInstance")
        scene:call("onMoveToPos", tonumber(point[1]), tonumber(point[2]), 2, 1, 1, true)
     end
    
       local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.actId), "actId")    

    CCSafeNotificationCenter:postNotification("FestivalActivitiesNpcBoxByActId_openIconNode",dict) 

end

-- function FavorabilityNode:onClickDonate()
--     -- self.ctrl:donate(self.actId, "200002", 10)
--     -- -- self.shopMallController:buyShopItem("33650003", 10)
--     local view = Drequire("game.FestivalActivities.Favorability.FavorabilityBuffView"):create(self.actId)
--     PopupViewController:addPopupInView(view)
--     -- self.ctrl:startTask(self.actId)
-- end

return FavorabilityNode