local FestivalActivitiesAllyFriendCell = class("FestivalActivitiesAllyFriendCell", cc.TableViewCell)

function FestivalActivitiesAllyFriendCell:create(actId, activityId)
    local cell = FestivalActivitiesAllyFriendCell.new(actId, activityId)
    Drequire("game.FestivalActivities.FestivalActivitiesAllyFriendCell_v2_ui"):create(cell, 0)
    return cell
end

function FestivalActivitiesAllyFriendCell:ctor(actId, activityId)
    self.actId = actId
    self.activityId = activityId
end

function FestivalActivitiesAllyFriendCell:refreshCell(info, idx)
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
        self.ui.m_stateTitle:setString("115242")
        self.ui.m_stateTitle:setColor(cc.c3b(46, 220, 15))
    else
        local now = getTimeStamp()
        local passDays = math.floor((now - atoi(self.m_info.offLineTime) / 1000) / 86400)
        self.ui.m_stateTitle:setString(getLang("3200097", tostring(passDays)))
        self.ui.m_stateTitle:setColor(cc.c3b(184, 172, 132))
    end

    if self.m_info.hasReturn == "1" then
        self.ui.m_shareBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("4250177"))
    else
        self.ui.m_shareBtn:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("111132"))
    end
end

function FestivalActivitiesAllyFriendCell:onClickShare()
    self.ctrl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()
    local data = self.ctrl:getData(self.activityId)
    local code = data and data.code or ""
    if ToNewServerController.getInstance().m_shareUrl ~= "" and code ~= "" then
        local curLanguage = LocalController:call("getLanguageFileName")
        local link = ToNewServerController.getInstance().m_shareUrl .. "code=" .. code .. "&lang=" .. curLanguage
    -- local link = "http://cokplayer.elexapp.com:8070/sharecode/test?code=" .. self.m_code .. "&lang=" .. curLanguage

        local view = Drequire("game.CommonPopup.CommonShareView"):create(2, nil, link, nil, "FestivalActivities_" .. self.actId, getLang("4249892", code))
        if view and view:hasAnyShareChannel() then
            PopupViewController:addPopupView(view)
        end
    end
end

return FestivalActivitiesAllyFriendCell