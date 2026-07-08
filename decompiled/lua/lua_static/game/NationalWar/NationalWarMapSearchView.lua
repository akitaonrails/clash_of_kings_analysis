local NationalWarMapSearchView =
    class(
    "NationalWarMapSearchView",
    function()
        return PopupBaseView:create()
    end
)
NationalWarMapSearchView.__index = NationalWarMapSearchView

local INPUTFIELD_CLOSE_EVENT = "InputFieldMultiLine.close"

local MAX_MSG_CHAR = 10 --消息内容最多10字符

function NationalWarMapSearchView:create(params)
    local view = NationalWarMapSearchView.new()
    Drequire("game.NationalWar.NationalWarMapSearchView_ui"):create(view)
    if view:initView(params) then
        return view
    else
        return nil
    end
end

function NationalWarMapSearchView:initView(params)
    local function TouchEvent(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    self.ui.m_titleLabel:setString(getLang("132023"))
    self.ui.m_titleLabel1:setString(getLang("112127"))
    self.ui.m_titleLabel2:setString(getLang("140047"))
    self.ui.m_titleLabel3:setString(getLang("132226"))

    --输入框
    local editSize = self.ui.m_editNode:getContentSize()
    self.m_editBox = InputFieldMultiLine:call("create", editSize, "", 20)
    self.nameMaxLen = MAX_MSG_CHAR
    self.m_editBox:call("setAddH", 5)
    self.m_editBox:call("setMaxChars", self.nameMaxLen)
    self.m_editBox:call("setLineNumber", 1)
    self.m_editBox:call("setFontColor", cc.c3b(236, 220, 170))
    self.m_editBox:call("setSwallowsTouches", true)
    self.m_editBox:call("setMoveFlag", true)
    self.m_editBox:call("setcalCharLen", true)
    self.m_editBox:call("setOnlySingleLine", true)
    self.m_editBox:call("setPlaceHolder", getLang("132013")) -- 请输入王国编号
    tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
    tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
    self.ui.m_editNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))
    self.editStr = ""

    self.serverList = params
    self:setView(self.serverList)
    return true
end

function NationalWarMapSearchView:setView(dataTbl)
    self.ui:setTableViewDataSource("m_listTableView", dataTbl)
end

function NationalWarMapSearchView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end

function NationalWarMapSearchView:onTouchMoved(x, y)
end

function NationalWarMapSearchView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchLayer, x, y) and not self.onTouch then
        self:onCloseButtonClick()
    end
end

--检查输入框内容
function NationalWarMapSearchView:onInputFieldCloseEvent(params)
    self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
    self.editStr = self.m_editBox:call("getText")
    local length = string.len(self.editStr)
    dump(self.editStr, "hxq self.editStr  is")
end

function NationalWarMapSearchView:onEnter()
    local function callback1(param)
        self:onInputFieldCloseEvent(param)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler1 = t:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, INPUTFIELD_CLOSE_EVENT)
end

function NationalWarMapSearchView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, INPUTFIELD_CLOSE_EVENT)
end

function NationalWarMapSearchView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
    local scene = WorldMapView:call("instance")
    if nil ~= scene then
        scene:call("resetClickState")
    end
end

function NationalWarMapSearchView:onSearchButtonClick()
    self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
    local input = self.m_editBox:call("getText")
    local dataTbl = {}
    for k, v in pairs(self.serverList or {}) do
        if tonumber(v.serverId) == tonumber(input) then
            table.insert( dataTbl, #dataTbl +1, v )
            break
        end
    end
    self:setView(dataTbl)
end

return NationalWarMapSearchView
