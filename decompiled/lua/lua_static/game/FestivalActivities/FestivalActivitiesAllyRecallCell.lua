local FestivalActivitiesAllyRecallCell = class("FestivalActivitiesAllyRecallCell", cc.Layer)

function FestivalActivitiesAllyRecallCell:create(activityId)
    local cell = FestivalActivitiesAllyRecallCell.new(activityId)
    Drequire("game.FestivalActivities.FestivalActivitiesAllyRecallCell_v2_ui"):create(cell, 0)
    return cell
end

function FestivalActivitiesAllyRecallCell:ctor(activityId)
    self.activityId = activityId
    
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function FestivalActivitiesAllyRecallCell:refreshCell(info, idx)
    self.m_info = info
    
    local picName = self.m_info.pic .. ".png"
	local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
	CCCommonUtilsForLua:setSpriteMaxSize(pic, 80)
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(pic)

    local picVer = atoi(self.m_info.picVer)
    local uid = self.m_info.uid
    if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
        self.m_headImgNode = HFHeadImgNode:call("create")
        self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 80, true)
    end

    self.ui.m_nameTitle:setString(self.m_info.name)
    if self.m_info.online == "1" then
        self.ui.m_stateTitle:setString(getLang("115242"))
        self.ui.m_stateTitle:setColor(cc.c3b(46, 220, 15))
    else
        self.ui.m_stateTitle:setString(getLang("115243"))
        self.ui.m_stateTitle:setColor(cc.c3b(222, 222, 222))
    end

    self.ui.m_connectTitle:setString(getLang("4250070"))
    self:refreshBox()
end

function FestivalActivitiesAllyRecallCell:refreshBox()
    local iconSize = self.ui.m_iconNode:getContentSize()
    if self.m_info.canSend == "1" then
        local icon = CCLoadSprite:createSprite("item302.png")
        icon:setPosition(iconSize.width / 2, iconSize.height / 2)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 60)
        self.ui.m_iconNode:removeAllChildren()
        self.ui.m_iconNode:addChild(icon)
    else
        local icon = CCLoadSprite:createSprite("quest_box.png")
        icon:setPosition(iconSize.width / 2, iconSize.height / 2)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 60)
        self.ui.m_iconNode:removeAllChildren()
        self.ui.m_iconNode:addChild(icon) 
    end
end

function FestivalActivitiesAllyRecallCell:connect()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local mAllianceId = playerInfo:call("getAllianceId")
    MailController:call("getInstance"):call("openMailDialogViewFirst", self.m_info.name, self.m_info.uid)
end

function FestivalActivitiesAllyRecallCell:sendGift()
    -- self.m_info.canSend = "0"
    -- self:refreshBox()
    require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance():sendAllyGift(self.activityId, self.m_info.uid)
end

function FestivalActivitiesAllyRecallCell:onEnter()
    registerScriptObserver(self, self.refreshBox, "MSG_FESTIVAL_ACTIVITIES_SEND_GIFT")
end

function FestivalActivitiesAllyRecallCell:onExit()
    unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_SEND_GIFT")
end

function FestivalActivitiesAllyRecallCell:onTouchBegan(x, y)
    if not self:isVisible(true) then
        return false
    end
    self.touchPoint = ccp(x, y)
    
    if isTouchInside(self.ui.m_connectBg, x, y) then
        self.touchType = 1
        return true
    end

    if isTouchInside(self.ui.m_iconNode, x, y) and self.m_info.canSend == "1" then
        self.touchType = 2
        return true
    end
end

function FestivalActivitiesAllyRecallCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    if self.touchType == 1 then
        self:connect()
    elseif self.touchType == 2 then
        self:sendGift()
    end
end

return FestivalActivitiesAllyRecallCell