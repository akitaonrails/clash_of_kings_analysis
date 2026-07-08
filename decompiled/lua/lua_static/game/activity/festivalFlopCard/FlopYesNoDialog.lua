local FestivalFlopCardController = require("game.activity.festivalFlopCard.FestivalFlopCardController")
local FlopYesNoDialog = class("FlopYesNoDialog", function()
    return PopupBaseView:create()
end
)
FlopYesNoDialog.__index = FlopYesNoDialog

local FLOP_CARD_ALL_ACK = "flopcard_all_cards_ack"
local FLOP_CARD_CELL_TOUCHED = "flopcard_cell_touched"
local FLOP_CARD_REFRESH_TOUCHED = "flopcard_refresh_touched"
local CELL_FLOP_FINISH = "cell_flop_finish"

local callFromRefresh = "REFRESH"
local callFromDraw = "DRAW"
local callFromDrawAll = "DRAW_ALL"
------------------------------------------ FlopYesNoDialog Start --------------------------------------------
-- params = {strTip=, strOkBtnTxt, strCancelBtnTxt, strOKMsgID=, strOKMsgKey=, strCallFrom="", onOkChkCallback=func}
function FlopYesNoDialog:createEx(params)
    -- dump(params, "FlopYesNoDialog:createEx+++", 10)
    local view = FlopYesNoDialog.new()
    Drequire("game.activity.festivalFlopCard.FlopYesNoDialog_ui"):create(view, 0)
    if view:initViewEx(params) == false then
        return nil
    end
    return view
end

function FlopYesNoDialog:create(tbl, index, callType)
    local view = FlopYesNoDialog.new()
    Drequire("game.activity.festivalFlopCard.FlopYesNoDialog_ui"):create(view, 0)
    if view:initView(tbl, index, callType) == false then
        return nil
    end
    return view
end

function FlopYesNoDialog:initViewEx(params)
    self.params = params
    self.params.strOKMsgKey = self.params.strOKMsgKey or ""
    self:initView(self.params.strTip, self.params.strOKMsgKey, self.params.strCallFrom)
end 

function FlopYesNoDialog:initView(tbl, index, callType)
    self.m_idx = index
    self.m_isChecked = false
    self.m_callType = callType

    registerTouchHandler(self)
    self:setTouchEnabled(true)

    local okBtnTxt = getLang("110031")
    local cancelBtnTxt = ""
    self.ui.m_cancelBtn:setVisible(false)
    self.ui.m_nameLabel:setString(getLang("107527"))
    self.ui.m_msgLabel:setString(getLang("9200651", tbl))
    if self.m_callType == callFromRefresh then
        self.ui.m_msgLabel:setString(getLang("9200660", tbl))
    elseif self.m_callType == callFromDrawAll then --一键翻牌
        -- 9200700=翻牌所有剩余卡牌，需要消耗{0}幸运币
        self.ui.m_msgLabel:setString(getLang("9200700", tbl))
        -- self.ui.m_finishShareNode:setVisible(false)
    elseif self.m_callType == "callFromNotEnoughCoin" then
        self.ui.m_msgLabel:setString(getLang("9461119"))
        self.ui.m_finishShareNode:setVisible(false)
    elseif self.m_callType == "callFromTodayAuto" then
        self.ui.m_msgLabel:setString(getLang("9461118",tbl))
    elseif self.params then 
        self.ui.m_msgLabel:setString(self.params.strTip or "")
        local bgSize = self.ui.m_bg:getContentSize() 
        self.ui.m_cancelBtn:setVisible(true)
        self.ui.m_okBtn:setPositionX(-130)
        okBtnTxt = self.params.strOkBtnTxt or ""
        cancelBtnTxt = self.params.strCancelBtnTxt or ""
    end
    self.ui.m_shareLab:setString(getLang("9200652"))
    self.ui.m_checkBox:setVisible(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, okBtnTxt)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, cancelBtnTxt)

    return true
end

function FlopYesNoDialog:onEnter()

end

function FlopYesNoDialog:onExit()
end

function FlopYesNoDialog:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        MyPrint("FlopYesNoDialog:onTouchEnded not touchInside m_touchNode")
        self:call("closeSelf")
    end
    return true
end

function FlopYesNoDialog:onTouchMoved(x, y)
end

function FlopYesNoDialog:onTouchEnded(x, y)
    if isTouchInside(self.ui.node_checkTips,x,y) then
        if self.m_isChecked then
            self.m_isChecked = false
            self.ui.m_checkBox:setVisible(false)
        elseif not self.m_isChecked then
            self.m_isChecked = true
            self.ui.m_checkBox:setVisible(true)
        end

        if self.m_callType == callFromDrawAll then
            local fKey = FestivalFlopCardController:getTodayNotShowKey()
            local tv = self.m_isChecked and "1" or "0"
            tv = tv .. ";" .. utils.trimTimeStampToZero(utils.timeNow()) + 86400
            utils.accessLocal(fKey,tv)
        elseif self.m_callType == "callFromTodayAuto" then
            local fKey = FestivalFlopCardController:getTodayAutoFlopKey()
            local tv = self.m_isChecked and "1" or "0"
            tv = tv .. ";" .. utils.trimTimeStampToZero(utils.timeNow()) + 86400
            utils.accessLocal(fKey,tv)
        end
    end
    
end

function FlopYesNoDialog:onOkBtnClick(  )
    --勾选今日不再提醒
    if self.m_isChecked then
        -- dump(self.params, "FlopYesNoDialog:onOkBtnClick+++")
        if self.params and self.params.onOkChkCallback then 
            self.params.onOkChkCallback()
        else
            local nextTime = getWorldTime() + 24 * 60 * 60
            cc.UserDefault:getInstance():setStringForKey("FLOPCARD_DRAW_TIPS_SHOW", tostring(nextTime))
        end
    end 
    
    local dict = CCDictionary:create() 
    dict:setObject(CCString:create(self.m_idx), 'idx')
    local postString = FLOP_CARD_CELL_TOUCHED
    if self.m_callType == callFromRefresh then
        postString = FLOP_CARD_REFRESH_TOUCHED
    elseif self.m_callType == callFromDrawAll then 
        postString = FLOP_CARD_ALL_ACK
    elseif self.m_callType == "callFromTodayAuto" then
        postString = "callFromTodayAuto"
    elseif self.m_callType == "callFromNotEnoughCoin" then
        postString = ""
    elseif self.params and self.params.strOKMsgID then 
        postString = self.params.strOKMsgID
    end

    if not string.isNilOrEmpty(postString) then
        CCSafeNotificationCenter:postNotification(postString, dict)
    end

    self:call("closeSelf")
    MyPrint("FlopYesNoDialog:closeSelf")
end

function FlopYesNoDialog:onCancelBtnClick(  )
    self:call("closeSelf")
    MyPrint("FlopYesNoDialog:closeSelf")
end

return FlopYesNoDialog







