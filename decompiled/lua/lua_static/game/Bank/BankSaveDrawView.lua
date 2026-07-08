--@author:mm
--@date:2017.02.07

--pre decl
local Drequire = Drequire
local Dprint = Dprint

local math = math
local cc = cc
local isTouchInside = isTouchInside
local CC_CMDITOA = CC_CMDITOA 
local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
local _lang = _lang
local _lang_1 = _lang_1
local _lang_2 = _lang_2
local _lang_3 = _lang_3
local _lang_4 = _lang_4
local PopupViewController = PopupViewController
local CCLoadSprite = CCLoadSprite
local pairs = pairs
local ipairs = ipairs
local table = table
local tonumber = tonumber
local tostring = tostring
local string = string
local isTouchTriggered = isTouchTriggered
local GlobalData = GlobalData

--const
local MSG_BANK_SAVE_DRAW = "msgBankSaveDraw"

--class
local BankSaveDrawView = class("BankSaveDrawView",
    function()
        return PopupBaseView:create()
    end
)

--fields
BankSaveDrawView.m_type = 0 --1=存/2=取
BankSaveDrawView.m_mainView = nil --主界面，带有数据

--functions
function BankSaveDrawView:create(type, mainView)
    local ret = BankSaveDrawView.new()
    if (ret and ret:initView(type, mainView)) then
        --
    else
        ret = nil
    end
    return ret
end

function BankSaveDrawView:initView(type, mainView)
    if self:init(true, 1) == false then
        Dprint("BankSaveDrawView init error")
        return false
    end

    self:setIsHDPanel(true)
    --读取ccbi
    if CCBLoadFile("ccbi/BankSaveDrawView_Lua.ccbi", self) == nil then
        return false
    end

    if CCCommonUtils:isIosAndroidPad() then
        self:setScale(2.0)
    end

    self.m_type = type
    self.m_mainView = mainView
    local pInfo = tostring(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold"))
    local title = 1 == self.m_type and _lang("149209") or _lang("149210")
    local inputText = 1 == self.m_type and _lang("149215") or _lang("149216")
    local goldText = 1 == self.m_type and _lang_1("149250", tostring(self:getMaxSave(false))) or _lang_1("149244", tostring(self.m_mainView.m_myTotalGold))
    local okText = 1 == self.m_type and _lang("149217") or _lang("149218")
    self.m_labelTitle:setString(title)
    self.m_labelInputGold:setString(inputText)
    self.m_labelCurrentGold:setString(goldText)
    local bc = require("game.Bank.BankConfig")
    local timeStamp = GlobalData:call("shared"):call("getTimeStamp")
    local timeText = CCCommonUtils:call("timeStampToMD", timeStamp + bc.k4 + bc.k3)

    Dprint("BankSaveDrawView:initView bc.k3/bc.k4", bc.k3, bc.k4)

    if 1 == self.m_type then --存钱限定
        self.m_labelTiming:setVisible(true)
        self.m_labelTiming:setString(_lang_1("149220", timeText))
        self.m_labelWillGet:setVisible(true)
        self.m_labelWillGet:setString(_lang_1("149253", tostring(self:getSaveIncome(0))))
    else
        self.m_labelTiming:setVisible(false)
        self.m_labelWillGet:setVisible(false)
    end

    CCCommonUtils:setButtonTitle(self.m_okBtn, okText)
    CCCommonUtils:call("setButtonSprite", self.m_okBtn, "Btn_grey.png")

    self:initSliderBar()

    registerNodeEventHandler(self)
    registerTouchHandler(self)

    return true
end

function BankSaveDrawView:onEnter()
    -- self:setTitleName(_lang("171014"))
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:setTouchEnabled(true)

    registerScriptObserver(self, self.savedrawSuccess, MSG_BANK_SAVE_DRAW)
    -- PopupBaseView:onEnter()
end

function BankSaveDrawView:onExit()
    self:setTouchEnabled(false)

    unregisterScriptObserver(self, MSG_BANK_SAVE_DRAW)
    -- PopupBaseView:onExit()
end

function BankSaveDrawView:onTouchBegan(x, y)
    Dprint("BankSaveDrawView:onTouchBegan(x, y) =", x, y)
    return true
end

function BankSaveDrawView:onTouchEnded(x, y)
    Dprint("BankSaveDrawView:onTouchEnded(x, y) =", x, y)
    if ( not isTouchInside(self.m_touchNode, x, y) ) then
        self:closeSelf()
    end
end

--获得最大可存储金币数额。flag:true=纳入本人已有金币限制，false=不考虑已有金币，直接计算本金限制。
function BankSaveDrawView:getMaxSave(flag)
    local maxSave = self.m_mainView.m_maxNum - self.m_mainView.m_capital
    if flag then
        local myGold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
        if maxSave > myGold then
            maxSave = myGold
        end
    end
    return maxSave
end

--获得本次存款30天后将会获得的收益数额。
function BankSaveDrawView:getSaveIncome(amount)
    return math.floor(amount * (self.m_mainView.m_yearRate / 365 / 100) * 30)
end

function BankSaveDrawView:initSliderBar()
    self.m_goldNum = 0

    local editSize = self.m_useEditNode:getContentSize();
    local editpic = CCLoadSprite:call("createScale9Sprite","text01.png");
    editpic:setContentSize(editSize);
    editpic:setInsetBottom(1);
    editpic:setInsetTop(1);
    editpic:setInsetRight(1);
    editpic:setInsetLeft(1);
    self.m_editBox = CCEditBox:create(editSize,editpic);
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC);
    self.m_editBox:setText("0");
    self.m_editBox:setMaxLength(30);
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE);
    self.m_editBox:setPosition(ccp(editSize.width/2, editSize.height/2));
    self.m_editBox:setFontColor(cc.c3b(255, 255, 255))
    self.m_useEditNode:addChild(self.m_editBox);

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn(self.m_editBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged(self.m_editBox:getText())     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
end

function BankSaveDrawView:editBoxTextChanged(text)
    local temp = ""
    for s in string.gmatch(text, "%d") do
        temp = temp .. s
    end
    if temp == "" then
        temp = "0"
    end
    local a = tonumber(temp)
    local aaaa = CC_CMDITOA(a)
    self.m_editBox:setText(aaaa)
end

function BankSaveDrawView:editBoxReturn()
    local numStr = self.m_editBox:getText()
    numStr = string.gsub(numStr, ",", "")
    local num = tonumber(numStr)
    num = math.ceil(num-0.5)
    if(num <= 0) then
        num = 0
    end

    self.m_goldNum = num

    --上限限定
    if 1 == self.m_type then --存钱
        -- if self.m_goldNum + self.m_mainView.m_capital > self.m_mainView.m_maxNum then --尝试存钱超过可能的最大限制
        local maxSave = self:getMaxSave(true)
        if self.m_goldNum > maxSave then
            self.m_goldNum = maxSave
        end
        -- end
    else --取钱
        if self.m_goldNum > self.m_mainView.m_myTotalGold then --尝试取钱超过存款
            self.m_goldNum = self.m_mainView.m_myTotalGold
        end
    end
    self.m_editBox:setText(CC_CMDITOA(self.m_goldNum)) --设置edtext 
    self.m_labelWillGet:setString(_lang_1("149253", tostring(self:getSaveIncome(self.m_goldNum))))

    --若为0，按钮置为灰色，但是仍然可实际点击。
    if 0 == self.m_goldNum then
        CCCommonUtils:call("setButtonSprite", self.m_okBtn, "Btn_grey.png")
    else
        CCCommonUtils:call("setButtonSprite", self.m_okBtn, "btn_green3.png")
    end
end

function BankSaveDrawView:savedrawSuccess(dict)
    local dictT = dictToLuaTable(dict)
    -- dump(dictT)
    --设置右上金币/主界面金币
    local gold = tonumber(dictT["gold"])
    Dprint("tonumber(gold) type/value ", type(gold), gold)
    UIComponent:call("updateGold", gold)
    if (self.m_mainView ~= nil) then
        self.m_mainView:setTotalNum(dictT["totalNum"])
        self.m_mainView.m_capital = tonumber(dictT["baseNum"])
    end


    --取钱特效
    local pNode = self.m_mainView.m_wealthNode
    local winSize = cc.Director:getInstance():getIFWinSize()
    local cornorPosWorld = cc.p(winSize.width-40,winSize.height-35)
    local cornorPos = pNode:convertToNodeSpace(cornorPosWorld)

    local srcPos, desPos, dura = nil, nil, 0
    if 1 == self.m_type then --存钱
        srcPos = cornorPos
        desPos = cc.p(0, 0)
        dura = 1.5
    else --取钱
        srcPos = cc.p(0, 0)
        desPos = cornorPos
        dura = 2.5
    end

    local dic1 = CCDictionary:create()
    for i=1,3 do
        dic1:setObject(CCString:create(tostring("particle/Collection_expF_" .. tostring(i))), "1")
        local particle2 = LuaController:comFunc("createParticleForLua", dic1)
        if nil ~=  particle2 then
            if (i==1) then
                particle2:setStartColor(cc.c4f(1.0, 0.77, 0, 1.0))
                particle2:setEndColor(cc.c4f(0, 0, 0, 0))
                particle2:setPositionType(1)
            elseif (i==2) then
                particle2:setStartColor(cc.c4f(1.0, 0.55, 0, 1.0))
                particle2:setEndColor(cc.c4f(1, 0.96, 0.5, 0))
                particle2:setPositionType(0)
            else                        
                particle2:setStartColor(cc.c4f(1.0, 0.9, 0, 1.0))
                particle2:setEndColor(cc.c4f(0, 0, 0, 0))
                particle2:setPositionType(1)
            end

            particle2:setTag(2000+i)
            particle2:setAutoRemoveOnFinish(true)
            pNode:addChild(particle2)
            particle2:setPosition(srcPos)

            local act2 = cc.MoveTo:create(dura, desPos)
            local ease2 = cc.EaseExponentialOut:create(act2)
            local rmv = cc.RemoveSelf:create()
            particle2:runAction(cc.Sequence:create(ease2, rmv))
        end
    end

    self:closeSelf()
end

function BankSaveDrawView:onOkClick(pSender, event)
    --错误判断开始。
    if self.m_mainView == nil then
        return
    end

    Dprint("BankSaveDrawView:onOkClick, before goldNum=", self.m_goldNum)

    --合理条件限定
    if 1 == self.m_type then --存钱
        if self.m_goldNum < self.m_mainView.m_minNum then --最小存储单位
            CCCommonUtils:call("flyHint", "", "", _lang_1("149229", tostring(self.m_mainView.m_minNum)))
            return
        end

        if self.m_goldNum + self.m_mainView.m_capital > self.m_mainView.m_maxNum then --尝试存钱超过最大本金限制
            CCCommonUtils:call("flyHint", "", "", _lang_1("149230", tostring(self.m_mainView.m_maxNum - self.m_mainView.m_capital)))
            return
        end
    else --取钱
        if self.m_goldNum <= 0 then --取0块是不行的
            CCCommonUtils:call("flyHint", "", "", _lang("149255"))
            return
        end

        if self.m_goldNum > self.m_mainView.m_myTotalGold then --尝试取钱超过存款
            CCCommonUtils:call("flyHint", "", "", _lang("149231"))
            return
        end
    end

    Dprint("BankSaveDrawView:onOkClick, after goldNum=", self.m_goldNum)

    local function yesFunc()
        local function laFunc(dictT, dict)
            CCSafeNotificationCenter:postNotification(MSG_BANK_SAVE_DRAW, dict)
        end

        if 1 == self.m_type then --存钱
            local cmd = BalanceInputCmd:create(0, self.m_goldNum, laFunc)
            cmd:send()
        else --取钱
            local cmd = BalanceDrawCmd:create(0, self.m_goldNum, laFunc)
            cmd:send()
        end
    end

    local text = ""
    if 1 == self.m_type then --存钱
        local income = self:getSaveIncome(self.m_goldNum)
        text = _lang_4("149222", tostring(self.m_goldNum), tostring(self.m_mainView.m_myTotalGold + self.m_goldNum), tostring(self.m_mainView.m_yearRate) .. "%", tostring(income))
    else --取钱
        text = _lang_2("149219", tostring(self.m_goldNum), tostring(self.m_mainView.m_myTotalGold - self.m_goldNum))
    end
    YesNoDialog:call("show", text, cc.CallFunc:create(yesFunc))
end


return BankSaveDrawView


