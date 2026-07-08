--[[ 
    14级天使兵设置
    @author: Awen
    @date: 2020-08-25
 ]]

local AngelArmySettingView_v2 = class("AngelArmySettingView_v2", function() return PopupBaseView:create() end)

-- type：1-出征 2-守城 3-编队
function AngelArmySettingView_v2.create(type, index)
    local view = AngelArmySettingView_v2.new()
    Drequire("game.army.angel.AngelArmySettingView_v2_ui"):create(view, 0)
    view:initView(type, index)
    return view
end

function AngelArmySettingView_v2:initView(type, index)
    registerTouchHandler(self)
    self.type = type
    self.index = index
    
    local viewSize = self.ui.m_nodeText:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0, 0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeText:addChild(scrollView)

    local contentLabel = cc.Label:create()
    contentLabel:setAnchorPoint(cc.p(0, 0))
    contentLabel:setSystemFontSize(20)
    contentLabel:setColor(cc.c3b(147, 147, 147))
    if isFunOpenByKey("14army_attack_anyway") then
        contentLabel:setString(getLang("52246688"))
    else
        contentLabel:setString(getLang("9712462"))
    end
    contentLabel:setPositionY(0)
    contentLabel:setDimensions(viewSize.width, 0)
    contentLabel:setAnchorPoint(cc.p(0, 0))
    scrollView:addChild(contentLabel)

    local labelSize = contentLabel:getContentSize()
    scrollView:setContentSize(cc.size(viewSize.width, labelSize.height))
    local viewSize = scrollView:getViewSize()
    if labelSize.height < viewSize.height then
        scrollView:setTouchEnabled(false)
        scrollView:setContentOffset(ccp(0, (viewSize.height - labelSize.height) / 2))
    else
        scrollView:setTouchEnabled(true)
        scrollView:setContentOffset(ccp(0, viewSize.height - labelSize.height))
    end

    -- 
    local data = {}
    local canTouch = true
    if type == 1 then
        local marchInfos = WorldController:call("getInstance"):getProperty("m_marchInfo")
        if marchInfos then
            for _, marchInfo in pairs(marchInfos) do
                if marchInfo:getProperty("ownerType") == PlayerType.PlayerSelf then
                    canTouch = false
                    break
                end
            end
        end
    elseif type == 3 then
        local controller = require("game.army.angel.AngelArmyController").getInstance()
        controller:resetFormatArmy()
        for _, value in ipairs(SpecialArmyGroupArr) do
            local armyId = TroopsController:call("getFormatSpecialArmyIdByIndex", self.index, value)
            controller:setFormatArmy(value, armyId)
        end
    end
    self.ui.m_labelDesc:setVisible(canTouch == false)

    local angel_army = CCCommonUtilsForLua:call("getPropByIdGroup","building", tostring(FUN_BUILD_NEWARMY), "angel_army")
    for _,v in ipairs(string.split(angel_army, "|") or {}) do
        local list = string.split(v, ";")
        if #list >= 2 then
            table.insert(data, {armyId = list[2], type = type, index = self.index, canTouch = canTouch})
        end
    end
    self.ui:setTableViewDataSource("m_tableView_1", data)

    local night_data = {}
    local night_army = CCCommonUtilsForLua:call("getPropByIdGroup","building", tostring(FUN_BUILD_NEWARMY), "night_army")
    for _,v in ipairs(string.split(night_army, "|") or {}) do
        local list = string.split(v, ";")
        if #list >= 2 then
            table.insert(night_data, {armyId = list[2], type = type, index = self.index, canTouch = canTouch})
        end
    end
    self.ui:setTableViewDataSource("m_tableView_2", night_data)

    return true
end

function AngelArmySettingView_v2:refreshView()
    self.ui.m_tableView_1:reloadData()
    self.ui.m_tableView_2:reloadData()
end

function AngelArmySettingView_v2:onEnter()
    registerScriptObserver(self, self.refreshView, "AngelArmySettingView:refreshView")
end

function AngelArmySettingView_v2:onExit()
    unregisterScriptObserver(self, "AngelArmySettingView:refreshView")
end
-------------------------------------------------------------- 
function AngelArmySettingView_v2:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    return true
end

function AngelArmySettingView_v2:onTouchMoved(x, y)
end

function AngelArmySettingView_v2:onTouchEnded(x, y)
    if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 50 then
        return
    end

    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self:onClickBtnClose()
    end
end

function AngelArmySettingView_v2:onClickBtnClose()
    self:call("closeSelf")
    if self.type == 1 then
        require("game.setting.SoildersMarchSettingController").getInstance():notifyMarchViewUpdate()
    elseif self.type == 2 then
        CCSafeNotificationCenter:postNotification(MSG_CITY_RESOURCES_UPDATE)
    elseif self.type == 3 then
        CCSafeNotificationCenter:postNotification("MarchFormationView::refreshData")
    elseif self.type == 4 then
        require("game.setting.SoildersMarchSettingController").getInstance():notifyMarchViewUpdate()
        postNotification("BattleView:onAngelArmyUpdate")
    end
end

return AngelArmySettingView_v2