-- 佣兵小组组队cell
local FestivalActivitiesMercenarySquadTeamCell = class("FestivalActivitiesMercenarySquadTeamCell", cc.TableViewCell)

function FestivalActivitiesMercenarySquadTeamCell:create()
    local cell = FestivalActivitiesMercenarySquadTeamCell.new()
    Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTeamCell_ui"):create(cell, 0)
    return cell
end

function FestivalActivitiesMercenarySquadTeamCell:ctor()
    self.msCtrl = require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadController").getInstance()
end

function FestivalActivitiesMercenarySquadTeamCell:refreshCell(info, idx)
    -- dump(info, "FestivalActivitiesMercenarySquadTeamCell:refreshCell", 10)
    self.m_info = info
    self.idx = idx
    
    self.ui.m_btnJoin:setVisible(false)
    self.ui.m_btnRemove:setVisible(false)
    self.ui.m_btnInvite:setVisible(false)
    self.ui.m_lblBuff:setVisible(false)
    self.ui.m_lblNoMember:setVisible(false)
    if self.m_info.cellType == 1 then -- 队伍列表
        self.ui.m_cityTitle:setString("")
        self.ui.m_stateTitle:setString("")
        self.ui.m_btnJoin:setVisible(true)
    elseif self.m_info.cellType == 2 then -- 小队成员
        self.ui.m_lblBuff:setVisible(true)
    elseif self.m_info.cellType == 3 then  -- 邀请列表
        self.ui.m_lblBuff:setVisible(true)
        self.ui.m_btnInvite:setVisible(true)
        self.ui.m_btnInvite:setEnabled(self.m_info.isInvited ~= 1)
    elseif self.m_info.cellType == 4 then  -- 成员管理
        self.ui.m_lblBuff:setVisible(true)
        self.ui.m_btnRemove:setVisible(true)
    end

    self:setBuffLabel()
    self:setName()
    self:setHead()
    self:setState()
    self:setLevel()

    if self.m_info.uid == utils.getSelfUid() then
        self.ui.m_btnJoin:setVisible(false)
        self.ui.m_btnRemove:setVisible(false)
        self.ui.m_btnInvite:setVisible(false)
    end  
end

function FestivalActivitiesMercenarySquadTeamCell:setBuffLabel()
    if self.ui.m_lblBuff:isVisible() == true then
        local playerType = self.msCtrl:judgePlayerType(self.m_info.registTime, self.m_info.swornTime)
        if playerType == 1 then -- 新玩家
            self.ui.m_lblBuff:setString(getLang("42804510", self.msCtrl:getNewPlayerBuffNum()))
        elseif playerType == 2 then -- 回归玩家
            self.ui.m_lblBuff:setString(getLang("42804511", self.msCtrl:getBackPlayerBuffNum()))
        else
            self.ui.m_lblBuff:setString("")
        end
    end
end

function FestivalActivitiesMercenarySquadTeamCell:setName()
	self.ui.m_nameTitle:setString(self.m_info.name or "")
end

function FestivalActivitiesMercenarySquadTeamCell:setHead()
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_sprPlus:setVisible(false)
    self.ui.m_lblNoMember:setVisible(false)
    if self.m_info.pic then
        local picName = self.m_info.pic .. ".png"
        local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
        CCCommonUtilsForLua:setSpriteMaxSize(pic, 80)
        self.ui.m_picNode:addChild(pic)

        local picVer = atoi(self.m_info.picVer)
        local uid = self.m_info.uid
        if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
            self.m_headImgNode = HFHeadImgNode:call("create")
            self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 80, true)
        end
    else
        self.ui.m_sprPlus:setVisible(true)
        self.ui.m_lblNoMember:setVisible(true)
        self.ui.m_lblBuff:setString("")
    end
end

function FestivalActivitiesMercenarySquadTeamCell:setLevel()
    self.ui.m_cityTitle:setString("")
    if self.m_info.mainBuildingLevel then
        local cityLevel = atoi(self.m_info.mainBuildingLevel)
        local desc = getLang("105249")
        if cityLevel > 30 then
            desc = desc .. getLang("160001") .. tostring(cityLevel - 30)
        else
            desc = desc .. tostring(cityLevel)
        end
        self.ui.m_cityTitle:setString(desc)
    end
end

function FestivalActivitiesMercenarySquadTeamCell:setState()
    self.ui.m_stateTitle:setString("")
    if self.m_info.offLineTime or self.m_info.online then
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
    end
end

function FestivalActivitiesMercenarySquadTeamCell:onClickJoin()
    self.ui.m_btnJoin:setEnabled(false)
    local params = {tp="sworn", teamUUID=self.m_info.tuuid}
    self.msCtrl:requestData("inviteYes", params)
end

function FestivalActivitiesMercenarySquadTeamCell:onClickRemove()
    self.ui.m_btnRemove:setEnabled(false)
    local params = {tp="sworn", removeUid=self.m_info.uid, teamUUID=self.m_info.tuuid}
    self.msCtrl:requestData("remove", params)
end

function FestivalActivitiesMercenarySquadTeamCell:onClickInvite()
    self.ui.m_btnInvite:setEnabled(false)
    local params =  {tp="sworn", inviteUid=self.m_info.uid, teamUUID=self.m_info.tuuid, inviteSid=self.m_info.sid}
    self.msCtrl:requestData("invite", params)
end

function FestivalActivitiesMercenarySquadTeamCell:onClickRole()
    if self.m_info.uid then
        PopupViewController:call("removeAllPopupView")
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("RoleInfoView"), "name")
        dict:setObject(CCString:create(self.m_info.uid), "uid")
        LuaController:call("openPopViewInLua", dict)
    end
end

return FestivalActivitiesMercenarySquadTeamCell