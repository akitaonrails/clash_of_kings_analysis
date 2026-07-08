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
local PopupViewController = PopupViewController
local CCLoadSprite = CCLoadSprite
local pairs = pairs
local ipairs = ipairs
local table = table
local tonumber = tonumber
local tostring = tostring
local isTouchTriggered = isTouchTriggered

Drequire("game.command.BalanceCommand")

--class
local BankMainView = class("BankMainView",
    function()
        return PopupBaseView:create()
    end
)

--fields
BankMainView.m_labelTitle = nil --label
BankMainView.m_lastIncome = nil --label
BankMainView.m_lastGold = nil --label
BankMainView.m_accumIncome = nil --label
BankMainView.m_accumGold = nil --label
BankMainView.m_wealthText = nil --label
BankMainView.m_yearRateText = nil --label
BankMainView.m_btnFaq = nil --button
BankMainView.m_btnRecord = nil --button
BankMainView.m_btnSave = nil --button
BankMainView.m_btnDraw = nil --button
BankMainView.m_myTotalGold = 0 --总金币，给存取界面使用
BankMainView.m_myFinTotalGold = 0 --存取之后的总金币，用于动画目标更新
BankMainView.m_myCurTotalGold = 0 --存取之后的总金币，用于动画目标更新
BankMainView.m_myNextIncomeTime = 0 --下次收益时间，秒，给存取界面使用
BankMainView.m_noticeText = nil --label，显示提示文本。
BankMainView.m_minNum = 0 -- 最小存储值
BankMainView.m_maxNum = 0 -- 最大存储值
BankMainView.m_capital = 0 -- 当前的本金
BankMainView.m_wealthNode = nil --本金所在的节点
BankMainView.m_redPoint = nil --红点
BankMainView.m_yearRate = 0 --利率数值
BankMainView.m_entry_updateGoldText = 0 --更新函数

--functions
function BankMainView:create()
    local ret = BankMainView.new()
    if (ret and ret:initView()) then
        --
    else
        ret = nil
    end
    return ret
end

function BankMainView:initView()
    if self:init(true,1) == false then
        Dprint("BankMainView init error")
        return false
    end

    self:setIsHDPanel(true)

    CCLoadSprite:doResourceByCommonIndex(8, true)

    --读取ccbi
    if CCBLoadFile("ccbi/BankMainView_Lua.ccbi", self) == nil then
        return false
    end
    self:setContentSize(cc.Director:getInstance():getIFWinSize())
    
    if CCCommonUtils:isIosAndroidPad() then
        self:setScale(2.0)
    end

    self.m_labelTitle:setString(_lang("149200"))
    self.m_lastIncome:setString(_lang("149203"))
    self.m_accumIncome:setString(_lang("149202"))
    self.m_wealthText:setString(_lang("149205"))
    self.m_yearRateText:setString(_lang("149206"))
    self.m_noticeText:setString(_lang("149248"))
    self.m_redPoint:setVisible(false) --默认关闭红点

    CCCommonUtils:setButtonTitle(self.m_btnRecord, _lang("149208"))
    CCCommonUtils:setButtonTitle(self.m_btnSave, _lang("149217"))
    CCCommonUtils:setButtonTitle(self.m_btnDraw, _lang("149218"))

    registerNodeEventHandler(self)

    return true
end

function BankMainView:onEnter()
    -- self:setTitleName(_lang("171014"))
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:setTouchEnabled(true)
    self:sendInitCommand()
    -- PopupBaseView:onEnter()
end

function BankMainView:onExit()
    self:setTouchEnabled(false)
    -- PopupBaseView:onExit()
    unscheduleScriptFunc(self.m_entry_updateGoldText) --保险
end

function BankMainView:sendInitCommand()
    local function laFunc(dictTable)
        self:refreshView(dictTable)
    end
    local cmd = BalanceInitCmd:create(laFunc)
    cmd:send()
end

function BankMainView:refreshView(dictT)
    Dprint("BankMainView:refreshView(dictT)")
    dump(dictT)

    self.m_myTotalGold = tonumber(dictT["totalNum"])
    self.m_myNextIncomeTime = tonumber(dictT["nextIncomeTime"]) --下次收益时间

    --昨日收益，0否判断。
    local lastG = tonumber(dictT["lastIncome"])
    if lastG <= 0 then --暂无收益
        self.m_lastGold:setString(_lang("149257"))
        self.m_lastGold:setSystemFontSize(30)
        self.m_goldIcon:setVisible(false)
    else
        self.m_lastGold:setString(CC_CMDITOA(lastG))
        self.m_lastGold:setSystemFontSize(60)
        self.m_goldIcon:setVisible(true)
    end

    --累计收益，0否判断。
    local accumG = tonumber(dictT["totalIncome"])
    if accumG <= 0 then --暂无收益
        self.m_accumGold:setString(_lang("149257"))
    else
        self.m_accumGold:setString(CC_CMDITOA(accumG))
    end

    self.m_wealthGold:setString(CC_CMDITOA(tostring(dictT["totalNum"])))
    self.m_yearRateNum:setString(string.format("%.2f", dictT["rate"]) .. "%")
    self.m_minNum = tonumber(dictT["min"])
    self.m_maxNum = tonumber(dictT["max"])
    self.m_capital = tonumber(dictT["baseNum"])
    self.m_yearRate = tonumber(string.format("%.2f", dictT["rate"]))

    --首次进入播放特效。
    -- dictT["effect"] = "1"
    if (dictT["effect"] == "1") then
    -- if true then
        require "game.animation.DropRdAni"
        local dropCCB = DropRdAni:create(RewardTypeConfig.R_GOLD)
        if CCCommonUtilsForLua:call("isIosAndroidPad") then
            dropCCB:setScale(2)
        end
        self:addChild(dropCCB)
        dropCCB:setPositionY(215)
        self.m_redPoint:setVisible(true)
        --收益的普通动画
        local big = cc.ScaleTo:create(0.5, 3)
        local small = cc.ScaleTo:create(0.2, 1)
        local action = cc.Sequence:create(big, small)
        self.m_lastGold:runAction(action)
    else
        self.m_redPoint:setVisible(false)
    end

    --设定刷新时间。
    local sysSec = GlobalData:call("shared"):call("getTimeStamp")
    local delaySec = self.m_myNextIncomeTime - sysSec
    Dprint("BankMainView:refreshView sysSec/nextSec/delaySec/effect", sysSec, self.m_myNextIncomeTime, delaySec, dictT["effect"])
    local function laFunc()
        self:sendInitCommand()
    end
    performWithDelay(self, laFunc, delaySec + 7) --多加5s以兼容误差

    --设置status值
    local status = tonumber(dictT["stat"])
    local pi = GlobalData:call("getPlayerInfo")
    pi:setProperty("bankStatus", status) --0-无事情,1=无存款,2=有收益.

    Dprint("BankMainView:refreshView effect/min/max/capital/status=", dictT["effect"], self.m_minNum, self.m_maxNum, self.m_capital, status, type(dictT["effect"]), type(self.m_minNum), type(self.m_maxNum))
end

function BankMainView:setTotalNum(num)
    local gold = tonumber(num)
    self.m_myFinTotalGold = gold
    self.m_myCurTotalGold = self.m_myTotalGold --在赋值之前
    self.m_myTotalGold = gold
    
    local pSizeSeq1 = cc.Sequence:create(cc.ScaleTo:create(0.1, 0.95), cc.ScaleTo:create(0.1, 1.15))
    self.m_wealthGold:runAction(cc.RepeatForever:create(pSizeSeq1))
    self.m_entry_updateGoldText = scheduleScriptFunc(self, self.updateGoldText, 0.05)

    self.m_wealthGold:setString(CC_CMDITOA(tostring(num)))
end

function BankMainView:updateGoldText()
    local value = math.floor(self.m_myFinTotalGold - self.m_myCurTotalGold)
    if (value == 0) then
        self.m_wealthGold:stopAllActions()
        self.m_wealthGold:setScale(1.0)
        self.m_wealthGold:setString(CC_CMDITOA(self.m_myTotalGold))
        unscheduleScriptFunc(self.m_entry_updateGoldText)
        self.m_entry_updateGoldText = 0
    else
        local absValue = math.abs(value)
        if (absValue > 25) then
            self.m_myCurTotalGold = self.m_myCurTotalGold + value/2
        elseif (absValue > 15) then
            self.m_myCurTotalGold = self.m_myCurTotalGold + 5 * value / absValue
        else
            self.m_myCurTotalGold = self.m_myCurTotalGold + value / absValue
        end
        self.m_wealthGold:setString(CC_CMDITOA(self.m_myCurTotalGold))
    end
end

function BankMainView:onFaqClick(pSender, event)
    Dprint("onRecordClick")
    FaqHelper:call("getInstance"):call("showSingleFAQ", "45258")
end

function BankMainView:onRecordClick(pSender, event)
    Dprint("onRecordClick")
    self.m_redPoint:setVisible(false)
    local BankRecordView = Drequire("game.Bank.BankRecordView")
    local brv = BankRecordView:create()
    PopupViewController:addPopupView(brv)
end

function BankMainView:onSaveClick(pSender, event)
    Dprint("onSaveClick")
    local BankSaveDrawView = Drequire("game.Bank.BankSaveDrawView")
    local bsdv = BankSaveDrawView:create(1, self)
    -- bsdv:savedrawSuccess()
    PopupViewController:addPopupView(bsdv)
end

function BankMainView:onDrawClick(pSender, event)
    Dprint("onDrawClick")
    local BankSaveDrawView = Drequire("game.Bank.BankSaveDrawView")
    local bsdv = BankSaveDrawView:create(2, self)
    -- bsdv:savedrawSuccess()
    PopupViewController:addPopupView(bsdv)
end

function BankMainView:onClickCloseBtn(pSender, event)
    self:closeSelf()
end

return BankMainView



