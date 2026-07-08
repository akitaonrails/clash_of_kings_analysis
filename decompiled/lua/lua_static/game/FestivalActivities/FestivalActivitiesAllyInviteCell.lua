local FestivalActivitiesAllyInviteCell = class("FestivalActivitiesAllyInviteCell", cc.TableViewCell)

function FestivalActivitiesAllyInviteCell:create(actId, activityId)
    local cell = FestivalActivitiesAllyInviteCell.new(actId, activityId)
    Drequire("game.FestivalActivities.FestivalActivitiesAllyInviteCell_v2_ui"):create(cell, 0)
    return cell
end

function FestivalActivitiesAllyInviteCell:ctor(actId, activityId)
    self.actId = actId
    self.activityId = activityId
end

function FestivalActivitiesAllyInviteCell:refreshCell(info, idx)
    self.m_info = info
    self.idx = idx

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
        local now = getTimeStamp()
        local passDays = math.floor((now - atoi(self.m_info.offLineTime) / 1000) / 86400)
        if passDays > 0 then
            self.ui.m_stateTitle:setString(getLang("3200097", tostring(passDays)))
        else
            local passHour = math.floor((now - atoi(self.m_info.offLineTime) / 1000) / 3600)
            passHour = (passHour == 0) and 1 or passHour
            self.ui.m_stateTitle:setString(getLang("3200099", tostring(passHour)))
        end
        self.ui.m_stateTitle:setColor(cc.c3b(184, 172, 132))
    end

    if self.m_info.invited then
        self.ui.m_inviteBtn:setEnabled(false)
    else
        self.ui.m_inviteBtn:setEnabled(true)
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_inviteBtn, getLang("115912"))

    local cityLevel = atoi(self.m_info.mainBuildingLevel)
    local desc = getLang("105249")
    if cityLevel > 30 then
        desc = desc .. getLang("160001") .. tostring(cityLevel - 30)
    else
        desc = desc .. tostring(cityLevel)
    end
    self.ui.m_cityTitle:setString(desc)
end

function FestivalActivitiesAllyInviteCell:onClickInvite()
    self.ui.m_inviteBtn:setEnabled(false)
    self.m_info.invited = true

    local playerInfo = GlobalData:call("getPlayerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local rank = allianceInfo:getProperty("rank")
    if rank > 3 then
        local cmd = Drequire("game.command.InvitesAllianceCommand"):create(self.m_info.uid)
        cmd:send()
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100119"))
    end
end

function FestivalActivitiesAllyInviteCell:onClickRole()
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("RoleInfoView"), "name")
    dict:setObject(CCString:create(self.m_info.uid), "uid")
    LuaController:call("openPopViewInLua", dict)
end

return FestivalActivitiesAllyInviteCell