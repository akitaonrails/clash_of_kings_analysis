-- @Author:fenghaibin 
-- @Date: 2019-11-29
-- @Description: 黄金探宝-升级锤子确认框

local GoldDigTreasureConfirm = class("GoldDigTreasureConfirm", PopupBaseView)

function GoldDigTreasureConfirm:create(tbl, callType)
    local view = GoldDigTreasureConfirm.new()
    Drequire("game.activity.GoldDigTreasure.GoldDigTreasureConfirm_ui"):create(view, 0)
    if view:initView(tbl, callType) then 
    	return view 
    end
end

function GoldDigTreasureConfirm:initView(tbl, callType)
    self.params = tbl
    self.m_isChecked = false
    self.m_callType = callType

    registerTouchHandler(self)
    self:setTouchEnabled(true)

    if self.params then
        if self.params.strTip then
            self.ui.m_labelContent:setString(self.params.strTip)
        end
        if self.params.strOkBtnTxt then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOK,self.params.strOkBtnTxt)
        end
        if self.params.strCancelBtnTxt then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCancel,self.params.strCancelBtnTxt)
        end

        self.m_strCheckIsNotShowToday = self.params.strCheckIsNotShowToday
    end

    self.ui.m_shareLab:setString(getLang("9200652"))
    self.ui.m_checkBox:setVisible(false)  
    return true
end

function GoldDigTreasureConfirm:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self:CheckIsShowAgainToday()
        self:call("closeSelf")
    end
    return true
end

function GoldDigTreasureConfirm:onTouchEnded(x, y)
    if isTouchInside(self.ui.node_checkTips,x,y) then
        if self.m_isChecked then
            self.m_isChecked = false
            self.ui.m_checkBox:setVisible(false)
        elseif not self.m_isChecked then
            self.m_isChecked = true
            self.ui.m_checkBox:setVisible(true)
        end
    end    
end

function GoldDigTreasureConfirm:onOkBtnClick(  )
    --勾选今日不再提醒
    self:CheckIsShowAgainToday()
    if self.params and self.params.onOkChkCallback then 
        self.params.onOkChkCallback()
    end
    self:call("closeSelf")
end


function GoldDigTreasureConfirm:onCancelBtnClick(  )
    self:CheckIsShowAgainToday()
    self:call("closeSelf")
end

function GoldDigTreasureConfirm:CheckIsShowAgainToday( )
    if self.m_isChecked then
        local nextTime = GlobalDataCtr.getTomorrowTime()
        cc.UserDefault:getInstance():setStringForKey(self.m_strCheckIsNotShowToday, tostring(nextTime))
    end
end 

function GoldDigTreasureConfirm:setNormalView()
    self.ui.m_sprBg3:setVisible(true)
    self.ui.m_sprBg1:setVisible(false)
    self.ui.m_sprBg2:setVisible(false)
    self.ui.m_sprTitle1:setVisible(false)
    self.ui.m_sprTitle2:setVisible(false)
    self.ui.m_labelTitle:setVisible(false)
    self.ui.m_labelContent:setColor(cc.c3b(255,255,255))
    self.ui.m_shareLab:setColor(cc.c3b(255,255,255))
end

return GoldDigTreasureConfirm