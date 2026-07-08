--虚空战场演讲输入界面
local VoidBattlefieldPublishView = class("VoidBattlefieldPublishView",function ()
    return PopupBaseView:create()
end)

local INPUTFIELD_CLOSE_EVENT = "InputFieldMultiLine.close"

local MAX_MSG_CHAR = 28 --消息内容最多28字符

function VoidBattlefieldPublishView:create()
    local view = VoidBattlefieldPublishView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldPublishView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function VoidBattlefieldPublishView:initView()
    local function TouchEvent(eventType,x,y)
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
    self.ui.m_labelInfo:setString(getLang("4514055"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnPublish, getLang("4514056"))

    --输入框
    local editSize = self.ui.m_editNode:getContentSize()
	self.m_editBox = InputFieldMultiLine:call("create", editSize, "", 22)
	self.nameMaxLen = MAX_MSG_CHAR
	self.m_editBox:call("setAddH", 5)
	self.m_editBox:call("setMaxChars", self.nameMaxLen)
	self.m_editBox:call("setLineNumber", 6)
	self.m_editBox:call("setFontColor", cc.c3b(236,220,170))	
	self.m_editBox:call("setSwallowsTouches", true)
	self.m_editBox:call("setMoveFlag", true)
	self.m_editBox:call("setcalCharLen", true)
	self.m_editBox:call("setOnlySingleLine", true)
	self.m_editBox:call("setPlaceHolder", getLang("134110"))	-- 134110=请输入文本……
	tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
	tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
	self.ui.m_editNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))   
    self.editStr = ""
    return true
end

function VoidBattlefieldPublishView:onTouchBegan( x,y)
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end

function VoidBattlefieldPublishView:onTouchMoved( x,y )
    
end

function VoidBattlefieldPublishView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and not self.onTouch then
        self:onClickBack()
    end
end

--检查输入框内容
function VoidBattlefieldPublishView:onInputFieldCloseEvent( params )
    self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")	
	self.editStr = self.m_editBox:call("getText")
	local length = string.len(self.editStr)
    dump(self.editStr,"hxq self.editStr  is")
end

function VoidBattlefieldPublishView:onEnter( )
    local function callback1(param) self:onInputFieldCloseEvent(param) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, INPUTFIELD_CLOSE_EVENT)
end

function VoidBattlefieldPublishView:onExit( )
    CCSafeNotificationCenter:unregisterScriptObserver(self, INPUTFIELD_CLOSE_EVENT)
end

function VoidBattlefieldPublishView:onClickBack()
    PopupViewController:call("removePopupView", self)
    local scene = WorldMapView:call("instance")
	if nil ~= scene then
        scene:call("resetClickState")
    end
end

function VoidBattlefieldPublishView:onClickPublish()
    self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
    local input = self.m_editBox:call("getText")
    local VoidBattlefieldSpeechCmd = Drequire("game.command.VoidBattlefieldSpeechCmd")
	local cmd = VoidBattlefieldSpeechCmd.create(tostring(input))
	cmd:send()
    self:onClickBack()
end

return VoidBattlefieldPublishView