local QueenWorldCupCreateTeamView = class("QueenWorldCupCreateTeamView",function ()
    return PopupBaseView:create()
end)

local MAX_MSG_CHAR = 15 --最多字符数
local MIN_MSG_CHAR = 3 --最少字符数
local qwcCtl = require("game.QueenWorldCup.QueenWorldCupController").getInstance()

function QueenWorldCupCreateTeamView:create()
    local view = QueenWorldCupCreateTeamView.new()
    Drequire("game.QueenWorldCup.QueenWorldCupCreateTeamView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function QueenWorldCupCreateTeamView:initView()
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
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCreate, getLang("4514056"))

    --输入框
    local editSize = self.ui.m_editNode:getContentSize()
	local sprite9 = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
    self.m_editNameBox = CCEditBox:create(editSize, sprite9)
    self.m_editNameBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    self.m_editNameBox:setText(getLang(""))
    self.m_editNameBox:setMaxLength(MAX_MSG_CHAR)
	self.m_editNameBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	self.m_editNameBox:setFontColor(cc.c3b(255, 255, 255))
	self.m_editNameBox:setFontSize(20)
    self.m_editNameBox:setPosition(ccp(editSize.width/2, editSize.height/2))
	self.ui.m_editNode:addChild(self.m_editNameBox)

	local function editCB(strEventName,pSender)
        if tostring(pSender) == "began" then
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            
        elseif tostring(pSender) == "return" then
               
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged(self.m_editNameBox:getText())     
        end
    end
    self.m_editNameBox:registerScriptEditBoxHandler(editCB) 
    return true
end

function QueenWorldCupCreateTeamView:onTouchBegan( x,y)
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end

function QueenWorldCupCreateTeamView:onTouchMoved( x,y )
    
end

function QueenWorldCupCreateTeamView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and not self.onTouch then
        self:onClickBack()
    end
end

function QueenWorldCupCreateTeamView:editBoxTextChanged(text)
	self.m_editNameBox:setFontColor(cc.c3b(255, 255, 255))
    local temp = ""
	temp = text
    self.m_editNameBox:setText(temp)
end

function QueenWorldCupCreateTeamView:onEnter( )
    local function chechNameFun() self:chechNameFun() end
    self.checkSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(chechNameFun, 0, false)
    self:chechNameFun(0.0)
end

function QueenWorldCupCreateTeamView:onExit( )
    if self.checkSchedule then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.checkSchedule)
    end
end

function ChangeNickNameView:chechNameFun(dt)
	-- local str = self.m_editNameBox:getText()
    -- local length = string.len(str)
    
	-- if (length == MAX_NAME_CHAR) then
	-- 	self.m_msgLabel:setString(getLang("106058"))
	-- 	self.m_msgLabel:setColor(cc.c3b(96, 49, 0))
	-- end

	-- if (self.m_lastName == str) then return end

	-- local correct, errIndex = luaCorrectUtfBytesName(str)
	-- MyPrint("luaCorrectUtfBytesName", correct, errIndex)
	-- if (not correct) then
	-- 	MyPrint("correctUtfBytes", str, errIndex)
	-- 	self.m_editBox:call("setText", "")
	-- 	self.m_msgLabel:setString(getLang("106057"))
	-- 	self.m_msgLabel:setColor(cc.c3b(96, 49, 0))
	-- 	self.m_msgLabel:setVisible(true)
	-- 	return
	-- end

	-- self.m_lastName = str

	-- local nickName = self.m_editBox:call("getText")
	-- local function callback(param) self:checkSuccess(param) end
end

function QueenWorldCupCreateTeamView:onClickBack()
    PopupViewController:call("removePopupView", self)
    local scene = WorldMapView:call("instance")
	if nil ~= scene then
        scene:call("resetClickState")
    end
end

function QueenWorldCupCreateTeamView:onClickCreate()
    local params = {name = self.m_editNameBox:getText()}
    qwcCtl:requestData(QUEENWORLDCUPCMD.CREATE, params)
    self:onClickBack()
end

return QueenWorldCupCreateTeamView