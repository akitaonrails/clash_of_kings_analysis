----------------------------
-- Author: zhangtao
-- Date: 2019-12-06
-- 防沉迷实名认证界面
----------------------------

local AntiAddictionRegisterView = class("AntiAddictionRegisterView", function()
    return cc.Layer:create()
end
)
AntiAddictionRegisterView.__index = AntiAddictionRegisterView

------------------------------------------ AntiAddictionRegisterView Start --------------------------------------------
function AntiAddictionRegisterView.create(param)
    -- dump("AntiAddictionRegisterView:create")
	local view = AntiAddictionRegisterView.new()
    Drequire("game.AntiAddiction.AntiAddictionRegisterView_ui"):create(view, 0)
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function AntiAddictionRegisterView:initView(param)
    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE_FOREVIEW)
    layer:addChild(self)
    setLowViewScale(self)
    DataController.AntiAddictionController:setShowViewState("AntiAddictionRegisterView")
    self.editBoxList = {}
    self.nameInfoList = {}
    self.showGuest = param.showGuest
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    local endTime = param.guestEndTime
    local countryName = PlayerInfoController:getRegCountry()
    if countryName == "TW" then
        -- 标题
        self.ui.m_pLabelTTF9:setString(getLang("41599021")) 
        -- 说明       
        -- self.ui.m_pLabelTTF10:setString(getLang())
        -- 身份证护照        
        self.ui.m_pLabelTTF11:setString(getLang("41599023"))
        -- 身份证护照名称
        self.ui.m_pLabelTTF13:setString(getLang("41599022"))        
    elseif countryName == "MO" then
        -- 标题
        self.ui.m_pLabelTTF9:setString(getLang("41599021")) 
        -- 说明       
        -- self.ui.m_pLabelTTF10:setString(getLang())
        -- 身份证护照        
        self.ui.m_pLabelTTF11:setString(getLang("41599023"))
        -- 身份证护照名称
        self.ui.m_pLabelTTF13:setString(getLang("41599022"))
    elseif countryName == "HK" then        
        -- 标题
        self.ui.m_pLabelTTF9:setString(getLang("41599021")) 
        -- 说明       
        -- self.ui.m_pLabelTTF10:setString(getLang())
        -- 身份证护照        
        self.ui.m_pLabelTTF11:setString(getLang("41599023"))
        -- 身份证护照名称
        self.ui.m_pLabelTTF13:setString(getLang("41599022"))        
    end

    if param.showGuest == true then
        if endTime > 0 then
            self.ui.m_cdLabel:setVisible(true)
            local cdComp = utils.attachCDForLabel(self.ui.m_cdLabel,
                endTime - getTimeStamp(),
                {{func=function (  )
                    self.showGuest = false
                    self.ui.m_guestBtn:setEnabled(false)
                end}},
                nil,
                nil,
                "41599006"
            )
        end
    else
        self.ui.m_guestBtn:setVisible(false)
        -- local posX = self.ui.m_mainNode:getContentSize().width / 2
        -- self.ui.m_authenticBtn:setPositionX(posX)
        -- self.ui.m_tipLabel:setPositionX(posX)
    end

    self:createEditBox(1)
    self:createEditBox(2)
    return true
end

function AntiAddictionRegisterView:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
    -- dump("AntiAddictionRegisterView:onEnter")

    registerScriptObserver(self, self.onRegistBack, "identifyinfo.regist.back")
end

function AntiAddictionRegisterView:onExit()
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
    -- dump("AntiAddictionRegisterView:onExit")

    unregisterScriptObserver(self, "identifyinfo.regist.back")
end

function AntiAddictionRegisterView:onTouchBegan(x, y)
    return true
end

function AntiAddictionRegisterView:onTouchMoved(x, y)

end

function AntiAddictionRegisterView:onTouchEnded(x, y)
end

function AntiAddictionRegisterView:createEditBox( index )

    local baseNode = self.ui["m_inputNode"..index]
    local sprite9 = CCLoadSprite:call("createScale9Sprite", "text03.png")

    local s = baseNode:getContentSize()
    local editBox = CCEditBox:create(s, sprite9)
    editBox:setAnchorPoint(ccp(0, 0))
    editBox:setFontSize(20)
    editBox:setPlaceHolder("")
    editBox:setMaxLength(50)
    editBox:setFontColor(cc.c3b(255, 255, 255))
    editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    editBox:setPosition(ccp(0, 0))
	editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    baseNode:addChild(editBox)
    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
            self:editBoxReturn(index)
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn(index)
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            -- self:editBoxTextChanged(editBox:getText())     
        end
    end
    editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    self.editBoxList[index] = editBox
    self.nameInfoList[index] = ""
end

function AntiAddictionRegisterView:editBoxReturn(index)
    local editBox = self.editBoxList[index]
    self.nameInfoList[index] = editBox:getText()
    -- dump(self.nameInfoList[index], "input content index: is: ")
end

-- 提交
function AntiAddictionRegisterView:onClickAuthentic()
    if self.nameInfoList[1] ~= "" and self.nameInfoList[2] ~= "" then

        -- 实名认证身份证增加一下18位判断,加反向开关
        if false and not CCCommonUtilsForLua:isFunOpenByKey("AntiAddictionEighteenTips_no") and self:checkAgeSmallEighteen() == true then  -- 关闭
            local function callback(result)
                if result then
                    self:onConfirm()
                end
                self.curView = nil
            end
            self.curView = Drequire("game.AntiAddiction.AntiAddictionTipsView").create({ 
                _callBack = callback,
                content = getLang("41599016"),
            })
        else
            self:onConfirm()
        end
    end
end

function AntiAddictionRegisterView:checkAgeSmallEighteen()
    local key = self.nameInfoList[2]
    if key == "" or #key ~= 18 then
        return false
    end

    local curTime = os.time()
    -- 年龄，预加载18岁，
    local year = tonumber(string.sub(key, 7, 10)) + 18
    local month = tonumber(string.sub(key, 11, 12))
    local day = tonumber(string.sub(key, 13, 14))
    local newData = {year =year, month = month, day =day, hour =0, min = 0, sec = 0}
    local newTime = os.time(newData)
    if newTime and newTime > curTime then
        return true
    end

    return false

end

function AntiAddictionRegisterView:onConfirm()
    DataController.AntiAddictionController:startRegist(self.nameInfoList[1], self.nameInfoList[2])
    self.ui.m_authenticBtn:setEnabled(fasle)
end

function AntiAddictionRegisterView:onRegistBack()
    -- dump("AntiAddictionRegisterView:onRegistBack 111111111")
    self.ui.m_authenticBtn:setEnabled(true)
    self.ui.m_tipLabel:setVisible(true)
    self:runAction(utils.getDelayAction(5, function (  )
        self.ui.m_tipLabel:setVisible(false)
    end))
end

-- 游客模式
function AntiAddictionRegisterView:onClickGuest()
    local function callback(result)
        if result then
            if self.showGuest then
                DataController.AntiAddictionController:setGuestState()
                self:closeSelf()
            end
        else
            self.curView = nil
        end
    end
    self.curView = Drequire("game.AntiAddiction.AntiAddictionTipsView").create({ 
        _callBack = callback,
        content = getLang("41599005"),
    })
end

function AntiAddictionRegisterView:onClickKefu()
    FaqHelper:call("getInstance"):call("showFaqHome")
end

function AntiAddictionRegisterView:onClickPrivacy()
    GameController:call("goTurntoUrl", "https://cok.elex-tech.com/privacy_cn.html")
end

function AntiAddictionRegisterView:GuestTimeEnd()
end

function AntiAddictionRegisterView:closeSelf()
    DataController.AntiAddictionController:setShowViewState(nil)
    self:removeFromParent()
end

return AntiAddictionRegisterView

