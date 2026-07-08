local FestivalActivitiesRankListCell =
    class(
    "FestivalActivitiesRankListCell",
    function()
        return cc.Layer:create()
    end
)

function FestivalActivitiesRankListCell:create()
    local view = FestivalActivitiesRankListCell.new()
    Drequire("game.FestivalActivities.FestivalActivitiesRankListCell_ui"):create(view, 0)
    return view
end

function FestivalActivitiesRankListCell:refreshCell(info, idx)
    dump(info, "FestivalActivitiesRankListCell:refreshCell")
    self.m_info = info
    self.m_index = idx
    self.ui.m_headNode:removeAllChildren()
    local info_pic = self.m_info.pic
    local info_picVer = self.m_info.picVer
    local info_uid = self.m_info.uid
    local info_picfraId = self.m_info.picfraId

    local head = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 55)
    self.ui.m_headNode:addChild(head)
    self.ui.m_sprBG1:setVisible(false)
    self.ui.m_sprBG2:setVisible(false)
    self.ui.m_sprBG3:setVisible(false)
    self.ui.m_numText:setVisible(false)
    self.ui.m_numspr1:setVisible(false)
    self.ui.m_numspr2:setVisible(false)
    self.ui.m_numspr3:setVisible(false)

    if (self.m_index == 0) then
        self.ui.m_sprBG1:setVisible(true)
        self.ui.m_numspr1:setVisible(true)
    elseif (self.m_index == 1) then
        self.ui.m_sprBG2:setVisible(true)
        self.ui.m_numspr2:setVisible(true)
    elseif (self.m_index == 2) then
        self.ui.m_sprBG3:setVisible(true)
        self.ui.m_numspr3:setVisible(true)
    else
        self.ui.m_numText:setVisible(true)
        self.ui.m_numText:setString(CC_ITOA(self.m_index + 1))
    end

    local gd = GlobalData:call("shared")
    if (info_uid == gd:getProperty("playerInfo"):getProperty("uid")) then
        self.ui.m_selfheadSpr:setVisible(true)
        self.ui.m_otherheadSpr:setVisible(false)
        self.ui.m_sprBG4:setVisible(true)
        self.ui.m_sprBG1:setVisible(false)
        self.ui.m_sprBG2:setVisible(false)
        self.ui.m_sprBG3:setVisible(false)
    else
        self.ui.m_selfheadSpr:setVisible(false)
        self.ui.m_otherheadSpr:setVisible(true)
        self.ui.m_sprBG4:setVisible(false)
    end

    self.ui.m_text1:setString(self.m_info.name)
    self.ui.m_text3:setString(self.m_info.score)
end

function FestivalActivitiesRankListCell:onEnter()
    function onTouch(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function FestivalActivitiesRankListCell:onExit()
end

function FestivalActivitiesRankListCell:onTouchBegan(x, y)
    if (isTouchInside(self.ui.m_selfheadSpr, x, y)) then
        self.m_startPoint = cc.p(x, y)
        return true
    end
    return false
end

function FestivalActivitiesRankListCell:onTouchMoved(x, y)
end

function FestivalActivitiesRankListCell:onTouchEnded(x, y)
    if (math.abs(y - self.m_startPoint.y) > 20 or math.abs(x - self.m_startPoint.x) > 20) then
        return
    end

    local gd = GlobalData:call("shared")
    --提前获得
    local info_pic = self.m_info.pic
    local info_picVer = self.m_info.picVer
    local info_uid = self.m_info.uid
    local info_name = self.m_info.name

    if (isTouchInside(self.ui.m_selfheadSpr, x, y)) then
        if (info_uid == gd:getProperty("playerInfo"):getProperty("uid")) then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("RoleInfoView_WithType"), "name")
            dict:setObject(CCInteger:create(1), "type")
            LuaController:call("openPopViewInLua", dict)
        else
            local pop = PlayerInfoBtnPopUpView:call("create")
            pop:call("InitCommonBtns", info_name, info_uid)
            PopupViewController:call("addPopupView", pop, false)
        end
        
    end
end

return FestivalActivitiesRankListCell
