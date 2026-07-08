--联盟标记
local AllianceMarkView = class("AllianceMarkView",function ()
    return PopupBaseView:create()
end)

local INPUTFIELD_CLOSE_EVENT = "InputFieldMultiLine.close"

local MAX_MSG_CHAR = 20 --消息内容最多20字符
local AllianceMarkController = require("game.WorldMapView.AllianceMark.AllianceMarkController").getInstance()
function AllianceMarkView:create(dict)
    local view = AllianceMarkView.new()
    Drequire("game.WorldMapView.AllianceMark.AllianceMarkView_ui"):create(view)
    if view:initView(dict) then
        return view
    end
end

function AllianceMarkView:initView(dict)
    if dict:objectForKey("point") then
        self.point = dict:objectForKey("point"):getValue()
    end
    if not self.point then
        return false
    end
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
    self.ui.m_titleLabel:setString(getLang("134101"))
    local point = WorldController:call('getPointByIndex', self.point)
    self.ui.m_labelInfo:setString("x: "..point.x.."   y: "..point.y)

    --输入框
    local editSize = self.ui.m_editNode:getContentSize()
	self.m_editBox = InputFieldMultiLine:call("create", editSize, "", 20)
	self.nameMaxLen = MAX_MSG_CHAR
	self.m_editBox:call("setAddH", 5)
	self.m_editBox:call("setMaxChars", self.nameMaxLen)
	self.m_editBox:call("setLineNumber", 1)
	self.m_editBox:call("setFontColor", cc.c3b(236,220,170))	
	self.m_editBox:call("setSwallowsTouches", true)
	self.m_editBox:call("setMoveFlag", true)
	self.m_editBox:call("setcalCharLen", true)
	self.m_editBox:call("setOnlySingleLine", true)
	self.m_editBox:call("setPlaceHolder", getLang("134110"))	-- 134110=请输入文本……
	tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 0))
	tolua.cast(self.m_editBox, "cc.Node"):setAnchorPoint(ccp(0, 0))
	self.ui.m_editNode:addChild(tolua.cast(self.m_editBox, "cc.Node"))   
    self:checkPoint() --检查当前点是否已经被标记，若被标记就显示对应的type
    self.editStr = ""
    return true
end

function AllianceMarkView:checkPoint()
    self.onClickType = AllianceMarkController:checkIsRallyPointByPos(self.point)
    if self.onClickType ~= -1 then
        self.ui["m_selectBG"..self.onClickType]:setVisible(true)
        self.ui.m_deleteBtnNode:setVisible(true)
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("6912003")) -- 6912003=该坐标已被标记
    else       
        self.ui.m_deleteBtnNode:setVisible(false)
    end
    --是否已达标记上限
    if not AllianceMarkController:checkCanMarkNewPoint() then
        self.ui.m_btnOK:setEnabled(false)
        self.ui.m_editNode:setVisible(false)
        self.ui.m_inputLayerColor:setVisible(false)
        self.ui.m_labelTips:setString(getLang("134100"))
    end
end

function AllianceMarkView:onTouchBegan( x,y)
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = true
        --选择标记
        for index=1,5 do
            if isTouchInside(self.ui["m_selectBG"..index],x,y) then
                self:onClickCell(index)
                break                
            end
        end
    else
        self.onTouch = false
    end
    return true
end

function AllianceMarkView:onTouchMoved( x,y )
    
end

function AllianceMarkView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and not self.onTouch then
        self:onClickBack()
    end
end

--点击Cell处理
function AllianceMarkView:onClickCell(index)
    local function resetBG_SPR()
        for i=1,5 do
            self.ui["m_selectBG"..i]:setVisible(false)
        end
        self.onClickType = -1
    end

    if self.onClickType == index then --已经被选择过
        resetBG_SPR()
    else
        resetBG_SPR()
        self.ui["m_selectBG"..index]:setVisible(true)
        self.onClickType = index
    end
end

--检查输入框内容
function AllianceMarkView:onInputFieldCloseEvent( params )
    self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")	
	self.editStr = self.m_editBox:call("getText")
	local length = string.len(self.editStr)
    dump(self.editStr,"hxq self.editStr  is")
	if (self.editStr == "") then
        self.m_editBox:call("setPlaceHolder", getLang("105214"))	--105214=在此输入昵称
    end
end

function AllianceMarkView:onEnter( )
    local function callback1(param) self:onInputFieldCloseEvent(param) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, INPUTFIELD_CLOSE_EVENT)
end

function AllianceMarkView:onExit( )
    CCSafeNotificationCenter:unregisterScriptObserver(self, INPUTFIELD_CLOSE_EVENT)
end

function AllianceMarkView:onClickBack()
    PopupViewController:call("removePopupView", self)
    local scene = WorldMapView:call("instance")
	if nil ~= scene then
        scene:call("resetClickState")
    end
end

--点击标记
function AllianceMarkView:onClickMark()
    if self.onClickType ~= -1 then
        local confirm = function ()
            local last_type = AllianceMarkController:checkIsRallyPointByPos(self.point)
            if last_type ~= -1 and self.onClickType ~= last_type then
                --该点已有标记，先删除上次的标记
                AllianceMarkController:deleteRallyPointById(last_type)            
            end
            local type = self.onClickType
            local pos = self.point
            self.m_editBox = tolua.cast(self.m_editBox, "InputFieldMultiLine")
            local msg = self.m_editBox:call("getText")
            AllianceMarkController:markPointByParams(type,pos,msg)
            self:onClickBack()
        end

        -- 6912002=确定发布联盟标记并通知盟友吗？
        YesNoDialog:call("showYesNoFun", getLang("6912002"), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
    end
end

--点击删除标记
function AllianceMarkView:onClickCancel()
    local confirm = function ()
        local type = AllianceMarkController:getPointTypeByPos(self.point)
        -- dump(type,"hxq type is")
        if nil ~= type then
            AllianceMarkController:deleteRallyPointById(type)
        end
        self:onClickBack()
    end

    -- 6912000=确定删除该联盟标记吗？
    YesNoDialog:call("showYesNoFun", getLang("6912000"), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

return AllianceMarkView