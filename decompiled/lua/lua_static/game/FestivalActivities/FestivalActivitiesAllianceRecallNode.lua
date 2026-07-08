local FestivalActivitiesAllianceRecallNode = class("FestivalActivitiesAllianceRecallNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesAllianceRecallNode_v2_ui"

function FestivalActivitiesAllianceRecallNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
    self:initBase()
    self:reqData()
end

function FestivalActivitiesAllianceRecallNode:create(actId, ccb_ui)
	local node = FestivalActivitiesAllianceRecallNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesAllianceRecallNode:initNode( )
	dump("override me")
	return true
end

function FestivalActivitiesAllianceRecallNode:initBase()
    self.ctrl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()
    --协议用父活动ID
    self.fatherActId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")

    self.listNode = self.ui.m_activeListNode
    local data = self.ctrl:getData(self.fatherActId)
    if data then
        if data.luckyReturnType == 1 then
            self.ui.m_tabNode:setVisible(false)
            self.listNode = self.ui.m_returnListNode
        end
    end
    --战友招募跳转
    -- local btnName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.fatherActId, "name")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("4249862"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_allyGiftBtn, getLang("4250155"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_allyMemberBtn, getLang("4250156"))

    if CCCommonUtilsForLua:isFunOpenByKey("alliance_return_player_list") then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_friendBtn, getLang("4250077"))
    else 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_friendBtn, getLang("4250157"))
    end

    self.listSize = self.listNode:getContentSize()
    self:onBtnGiftClick()
    self:reqData()
end

function FestivalActivitiesAllianceRecallNode:reqData()
	-- self.ctrl:reqData(self.fatherActId)
end

function FestivalActivitiesAllianceRecallNode:onEnter()
    registerScriptObserver(self, self.refreshBtn, "MSG_FESTIVAL_ACTIVITIES_SEND_GIFT")
    registerScriptObserver(self, self.popRedPacket, "FestivalActivitiesAllyGiftCell_popRedPacket")
end

function FestivalActivitiesAllianceRecallNode:onExit()
    unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_SEND_GIFT")
    unregisterScriptObserver(self, "FestivalActivitiesAllyGiftCell_popRedPacket")
end
function FestivalActivitiesAllianceRecallNode:popRedPacket(ref)
    if ref == nil then return end
    local tbl = dictToLuaTable(ref)
    if tbl.activityId ~= self.actId then return end
    local data = self.ctrl:getData(self.fatherActId)
    data.redEnvelope.reqSendRedP = function (index)
        -- body
        self.ctrl:reqSendRP(self.fatherActId,index)
    end
  
    local view  = Drequire("game.FestivalActivities.FestivalActAllianceRecallRedPNode"):create(data.redEnvelope)
   
    local scene = CCDirector:sharedDirector():getRunningScene()
    scene:addChild(view)
  
end

function FestivalActivitiesAllianceRecallNode:onBtnGiftClick()
    self.ui.m_allyMemberBtn:setEnabled(true)
    self.ui.m_allyGiftBtn:setEnabled(false)
    self.ui.m_friendBtn:setEnabled(true)

    if self.recallNode then self.recallNode:setVisible(false) end
    if self.friendNode then self.friendNode:setVisible(false) end

    if not self.giftNode then
        self.giftNode = Drequire("game.FestivalActivities.FestivalActivitiesAllyGiftNode"):create(self.fatherActId, self.actId, self.listSize)
        self.listNode:addChild(self.giftNode)
    end
    self.giftNode:setVisible(true)
    self.ui.m_gotoBtn:setEnabled(true)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("4249862"))
end

function FestivalActivitiesAllianceRecallNode:refreshBtn()
    if self.recallNode and self.recallNode:isVisible(true) then
        local canSend = self.ctrl:canSendAll(self.fatherActId)
        self.ui.m_gotoBtn:setEnabled(canSend)
    end
end

function FestivalActivitiesAllianceRecallNode:onBtnAllyClick()
    if CCCommonUtilsForLua:isFunOpenByKey("alliance_return_2nd") then   
        self.ui.m_allyMemberBtn:setEnabled(false)
        self.ui.m_allyGiftBtn:setEnabled(true)
        self.ui.m_friendBtn:setEnabled(true)

        if self.giftNode then self.giftNode:setVisible(false) end
        if self.friendNode then self.friendNode:setVisible(false) end

        if not self.recallNode then
            self.recallNode = Drequire("game.FestivalActivities.FestivalActivitiesAllyRecallNode"):create(self.fatherActId, self.listSize)
            self.ui.m_activeListNode:addChild(self.recallNode)
        end
        self.recallNode:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("4250183"))

        local canSend = self.ctrl:canSendAll(self.fatherActId)
        self.ui.m_gotoBtn:setEnabled(canSend)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

function FestivalActivitiesAllianceRecallNode:onBtnFriendClick()
    if CCCommonUtilsForLua:isFunOpenByKey("alliance_return_2nd") then 
        self.ui.m_allyMemberBtn:setEnabled(true)
        self.ui.m_allyGiftBtn:setEnabled(true)
        self.ui.m_friendBtn:setEnabled(false)
        if self.giftNode then self.giftNode:setVisible(false) end
        if self.recallNode then self.recallNode:setVisible(false) end

        if not self.friendNode then
            if CCCommonUtilsForLua:isFunOpenByKey("alliance_return_player_list") then
                self.friendNode = Drequire("game.FestivalActivities.FestivalActivitiesAllyInviteNode"):create(self.actId, self.fatherActId, self.listSize)
            else
                self.friendNode = Drequire("game.FestivalActivities.FestivalActivitiesAllyFriendNode"):create(self.actId, self.fatherActId, self.listSize)
            end
            self.ui.m_activeListNode:addChild(self.friendNode)
        end
        self.friendNode:setVisible(true)
        self.ui.m_gotoBtn:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("4249862"))
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

function FestivalActivitiesAllianceRecallNode:onClickGoto()
    if self.recallNode and self.recallNode:isVisible(true) then
        self.ctrl:sendAllGifts(self.fatherActId)
        self.ui.m_gotoBtn:setEnabled(false)
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(self.fatherActId), "activityId")
        CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_OPEN_ACTIVIY", dict)
    end
end

function FestivalActivitiesAllianceRecallNode:onClickTip()
    local text = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(text))
    PopupViewController:addPopupView(view)
end

return FestivalActivitiesAllianceRecallNode