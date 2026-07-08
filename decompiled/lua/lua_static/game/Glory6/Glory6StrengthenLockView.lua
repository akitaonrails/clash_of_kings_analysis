local Glory6StrengthenLockView = class("Glory6StrengthenLockView", PopupBaseView)

function Glory6StrengthenLockView:create(armyId)
    local view = Glory6StrengthenLockView.new(armyId)
    Drequire("game.Glory6.Glory6StrengthenLockView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function Glory6StrengthenLockView:ctor(armyId)
    self.armyId = armyId
end

function Glory6StrengthenLockView:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setHDPanelFlag(true)
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.nodeccb:setScale(2.0)
    end

    local function close() self:call("closeSelf") end
    local lockData = require("game.Glory6.Glory6Manager").getLockDataByArmyId(self.armyId)
    for index, value in ipairs(lockData) do
        lockData[index]["cb"] = close
    end
    self.ui:setTableViewDataSource("m_listView", lockData)

	LuaController:call("doResourceByCommonIndex", 202, true)
    LuaController:call("doResourceByCommonIndex", 200, true)
	CCLoadSprite:call("loadDynamicResourceByName", "AngelArmy")

    local armyName = ArmyController:call("getArmyNameById", self.armyId)
    self.ui.m_titleTxt:setString(armyName)
    self.ui.m_lockTxt:setString(getLang("2910514"))

    local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", tostring(self.armyId), "icon")
    local spr = CCLoadSprite:call("createSprite", pic .. ".png")
    spr:setAnchorPoint(ccp(0.5, 0.5))
    spr:ignoreAnchorPointForPosition(false)
    self.ui.m_picNode:addChild(spr)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 408, true)

    return true
end

function Glory6StrengthenLockView:onEnter()

end

function Glory6StrengthenLockView:onExit()

end

function Glory6StrengthenLockView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end

    return false
end

function Glory6StrengthenLockView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

function Glory6StrengthenLockView:onClickBtnClose()
    self:call("closeSelf")
end

return Glory6StrengthenLockView
