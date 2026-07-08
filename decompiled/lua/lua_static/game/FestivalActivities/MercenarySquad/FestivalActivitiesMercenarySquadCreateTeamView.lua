-- 佣兵小队创建队伍界面
local FestivalActivitiesMercenarySquadCreateTeamView = class("FestivalActivitiesMercenarySquadCreateTeamView",function ()
    return PopupBaseView:create()
end)

local MAX_MSG_CHAR = 16 --最多字符数
local MIN_MSG_CHAR = 3 --最少字符数

function FestivalActivitiesMercenarySquadCreateTeamView:create()
    local view = FestivalActivitiesMercenarySquadCreateTeamView.new()
    Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadCreateTeamView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function FestivalActivitiesMercenarySquadCreateTeamView:initView()
    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.msCtrl = require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadController").getInstance()
    
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)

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

function FestivalActivitiesMercenarySquadCreateTeamView:onTouchBegan( x,y)
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end

function FestivalActivitiesMercenarySquadCreateTeamView:onTouchMoved( x,y )
    
end

function FestivalActivitiesMercenarySquadCreateTeamView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and not self.onTouch then
        self:onClickBack()
    end
end

function FestivalActivitiesMercenarySquadCreateTeamView:editBoxTextChanged(text)
	self.m_editNameBox:setFontColor(cc.c3b(255, 255, 255))
    local temp = ""
	temp = text
    self.m_editNameBox:setText(temp)
end

function FestivalActivitiesMercenarySquadCreateTeamView:onEnter( )
    
end

function FestivalActivitiesMercenarySquadCreateTeamView:onExit( )
    
end

function FestivalActivitiesMercenarySquadCreateTeamView:onClickBack()
    PopupViewController:call("removePopupView", self)
    local scene = WorldMapView:call("instance")
	if nil ~= scene then
        scene:call("resetClickState")
    end
end

function FestivalActivitiesMercenarySquadCreateTeamView:onClickCreate()
    local params = {tp="sworn", name=self.m_editNameBox:getText()}
    if string.len(params.name) >= MIN_MSG_CHAR and  string.len(params.name) <= MAX_MSG_CHAR then
        self.msCtrl:requestData("create", params)
        self:onClickBack()
    end
end

return FestivalActivitiesMercenarySquadCreateTeamView