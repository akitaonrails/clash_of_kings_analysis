local MonthCardSpecialView = class("MonthCardSpecialView", function()
    return PopupBaseView:create()
end)
MonthCardSpecialView.__index = MonthCardSpecialView

local SPECIAL_MONTH_CARD_INFO = "miraclestone.data"
local touchDelta = 100
------------------------------------------ MonthCardSpecialView：主界面 Start --------------------------------------------
function MonthCardSpecialView:create(info)
    local mgrIns = require("game.LiBao.MonthCard.MonthCardController").getInstance()
    local openFlag = mgrIns:_isReturnPerIsOpen()
    local viewClass = openFlag and Drequire("game.WelfareIntegrate.monthCard.MonthCardSpecialViewV1") or MonthCardSpecialView
    local view = viewClass.new()
    Drequire("game.WelfareIntegrate.monthCard.MonthCardSpecialView_ui"):create(view, 0, nil, openFlag and "MonthCardSpecialViewV1.ccbi" or nil)
    if view:initView(info) == false then
        return nil
    end
    return view
end

function MonthCardSpecialView:initView(info)

    local size =     self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))
    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.txt_value1 ,hideNodeName = "txt_value1",parent = self.ui})
    
    Dprint("MonthCardSpecialView:initView")
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.m_canRewardNum = 0
    self.m_collectNum = 0
    self.m_lastRewardMirStoneTime = 0
    self.m_newRewardNum = 0
    self.m_suchDayRewardNum = 0
    self.m_alreadyGetNum = 0

    self.m_isGet = false

   

    return true
end

function MonthCardSpecialView:refreshView( info )
    self.m_info = info.data[1]
    if not self.m_info.goldItem then
        return false
    end
    
    -- dump(self.m_info.goldItem, "MonthCardSpecialView:initView goldItem")
    -- dump(self.m_info.monthData, "MonthCardSpecialView:initView monthData")
    -- dump(self.m_info.monthData.rewards, "MonthCardSpecialView:initView monthData rewards")
    
    if not self.m_info.monthData then
        self.m_info.monthData = MonthCardController.getInstance():getMonthcardInfo(SPECIAL_MONTH_CARD_ID_QJS)
        -- dump(monthCard, "monthCardmonthCardmonthCardmonthCard",10)
        -- if not self.m_info.monthData then
            return false
        -- end
    end

    --添加礼包信息
    self.ui.node_libao:removeAllChildren()
    local path = "game.LiBao.LuaGoldExchangeAdView"
    local advNode = Drequire(path).new("204")
    if advNode then 
        advNode:setAnchorPoint(0.5,1)
        self.ui.node_libao:addChild(advNode)
        self.ui.node_libao:setScale(0.65)
    end

    --初始化UI
    self.ui.m_titleLbl:setString(getLang("9000049"))

    -------------------------- down --------------------------
    --title
    self.ui.node_buttom:getChildByTag(1):setString(getLang("9000049"))

    --pic
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.spr_qijishi, not self.m_info.monthData.mBuy)
    self.ui.node_buttom:getChildByTag(8):setVisible(self.m_info.monthData.mBuy)

    local leftTime
    if self.m_info.monthData.mCount and self.m_info.monthData.mTimes then
        leftTime = tonumber(self.m_info.monthData.mCount) - tonumber(self.m_info.monthData.mTimes)
    end
    local dateLabel6 = IFHyperlinkText:call("create","<s 16><c 939393ff>" .. getLang("9000062", "<s 16><c 84e9aaff>" .. leftTime .. "<s 16><c 939393ff>"),self.ui.node_buttom:getChildByTag(8):getContentSize(), true, false)
    dateLabel6:setAnchorPoint(cc.p(0, 0))
    self.ui.node_buttom:getChildByTag(8):removeAllChildren()
    self.ui.node_buttom:getChildByTag(8):addChild(dateLabel6)

    local tblCivilazationWonders = MonthCardController.getInstance().tblCivilazationWonders
    if self.m_info.monthData.mBuy then -- 是否激活
        self.m_getPercent = tblCivilazationWonders.k11
        self.ui.node_buttom:getChildByTag(7):setString(getLang("9000060"))
        self.ui.node_buttom:getChildByTag(7):setColor(cc.c3b(132, 233, 170))
    else
        self.m_getPercent = tblCivilazationWonders.k10
        self.ui.node_buttom:getChildByTag(7):setString(getLang("9000059"))
        self.ui.node_buttom:getChildByTag(7):setColor(cc.c3b(147, 147, 147))
    end

    --content
    local dateLabel3 = IFHyperlinkText:call("create",getLang("9000056"),self.ui.node_buttom:getChildByTag(2):getContentSize(), false, false)
    dateLabel3:setAnchorPoint(cc.p(0, 0.5))
    self.ui.node_buttom:getChildByTag(2):removeAllChildren()
    self.ui.node_buttom:getChildByTag(2):addChild(dateLabel3)

    local dateLabel4 = IFHyperlinkText:call("create",getLang("9000057"),self.ui.node_buttom:getChildByTag(3):getContentSize(), false, false)
    dateLabel4:setAnchorPoint(cc.p(0, 0.5))
    self.ui.node_buttom:getChildByTag(3):removeAllChildren()
    self.ui.node_buttom:getChildByTag(3):addChild(dateLabel4)

    local dateLabel5 = IFHyperlinkText:call("create",getLang("9000058"),self.ui.node_buttom:getChildByTag(4):getContentSize(), false, false)
    dateLabel5:setAnchorPoint(cc.p(0, 1))
    self.ui.node_buttom:getChildByTag(4):removeAllChildren()
    self.ui.node_buttom:getChildByTag(4):addChild(dateLabel5)

    local dateLabel6 = IFHyperlinkText:call("create","<s 24><c ecdcaaff>"..getLang("9000068", "  <s 24><c ffea00ff>" .. self.m_newRewardNum),self.ui.node_buttom:getChildByTag(9):getContentSize(), false, false)
    dateLabel6:setAnchorPoint(cc.p(0, 0.5))
    self.ui.node_buttom:getChildByTag(9):removeAllChildren()
    self.ui.node_buttom:getChildByTag(9):addChild(dateLabel6)

    self.ui.node_buttom:getChildByTag(6):setString(getLang("9000061"))

    -- buttom
    if not self.m_info.monthData.mBuy then -- 是否购买
        self.ui.m_buyLibaoButton:setVisible(true)
        self.ui.txt_value1:setVisible(true)
        self.ui.node_buttom:getChildByTag(6):setVisible(true)
        self.ui.node_buttom:getChildByTag(9):setVisible(true)
        if self.payButton then
            self.payButton:setVisible(true)
        end 
        Dprint("node_buttom:getChildByTag(8)node_buttom:getChildByTag(8)")
    else
        self.ui.m_buyLibaoButton:setVisible(false)
        self.ui.txt_value1:setVisible(false)
        self.ui.node_buttom:getChildByTag(6):setVisible(false)
        self.ui.node_buttom:getChildByTag(9):setVisible(false)
        if self.payButton then
            self.payButton:setVisible(false)
        end 
        Dprint("node_buttom:getChildByTag(8)node_buttom:getChildByTag(8)")
    end

    local label = LuaController:call("getDollarString", self.m_info.goldItem.dollar, self.m_info.goldItem.product_id)
    self.ui.txt_value1:setString(label)
    if  self.payButton then 
        local  bullionPrice = math.ceil(tonumber(self.m_info.goldItem.dollar or 0))
        self.payButton:setString(bullionPrice)
    end 
    -------------------------- middle --------------------------
    -- collectNum * 10% - （collectNum - canrewardNum）
    -- collectNum * 10%向上取整
    if not self.m_isGet then
        local tempcollectNum = math.ceil(self.m_collectNum * self.m_getPercent / 100)
        self.m_canCollect = tempcollectNum - (self.m_collectNum - self.m_canRewardNum)
        if CCCommonUtilsForLua:isFunOpenByKey("alliance_wonders_times") then
            self.m_canCollect = self.m_suchDayRewardNum
        end
        if self.m_canCollect > 0 then
            -- 上次领取时间
            if self.m_lastRewardMirStoneTime and ActivityController:call("checkIsToday", self.m_lastRewardMirStoneTime) == true then 
                -- 是领取当天，不可重复领取
                self.m_canCollect = 0
            end
        end

        if self.m_canCollect > 0 then 
            self.ui.m_getRewardButton:setEnabled(true)
        else
            self.ui.m_getRewardButton:setEnabled(false)
        end
    else
        self.m_canCollect = 0
    end

    local dateLabel1 = IFHyperlinkText:call("create","<s 24><c ecdcaaff>"..getLang("9000051", "  <s 24><c 84e9aaff>" .. self.m_newRewardNum),self.ui.node_middle:getChildByTag(1):getContentSize(), true, false)
    dateLabel1:setAnchorPoint(cc.p(0.5, 0.5))
    self.ui.node_middle:getChildByTag(1):removeAllChildren()
    self.ui.node_middle:getChildByTag(1):addChild(dateLabel1)

    local dateLabel2 = IFHyperlinkText:call("create","<s 24><c ecdcaaff>"..getLang("9000052", "  <s 24><c 84e9aaff>" .. self.m_suchDayRewardNum),self.ui.node_middle:getChildByTag(2):getContentSize(), true, false) -- 9000052=免费领取:{0}
    dateLabel2:setAnchorPoint(cc.p(0.5, 0.5))
    self.ui.node_middle:getChildByTag(2):removeAllChildren()
    self.ui.node_middle:getChildByTag(2):addChild(dateLabel2)

    self.ui.node_middle:getChildByTag(3):setString(getLang("9000053"))
    self.ui.node_middle:getChildByTag(4):setString("(" .. self.m_getPercent .. "%)")
    self.ui.node_middle:getChildByTag(5):setString(getLang("9000054"))

    local dateLabel7 = IFHyperlinkText:call("create","<s 18><c ecdcaaff>"..getLang("9000067", "  <s 18><c ffea00ff>" .. self.m_alreadyGetNum),self.ui.node_middle:getChildByTag(6):getContentSize(), true, false)
    dateLabel7:setAnchorPoint(cc.p(0.5, 0.5))
    self.ui.node_middle:getChildByTag(6):removeAllChildren()
    self.ui.node_middle:getChildByTag(6):addChild(dateLabel7)


end 

function MonthCardSpecialView:refreshData(  )
    local monthCardData = MonthCardController.getInstance():getSpecialMonthCardInfo()
    if monthCardData then 
        self:refreshView(monthCardData)
    end  
end

function MonthCardSpecialView:onClickClose(  )
    self:call("closeSelf")
end

 -- - "SpecialMonthCardInfoCommand tbl ~~~~~~~~~~" = {
 -- -     "_cok_"                  = "223269000204"
 -- -     "addingTime"             = "1543224358"
 -- -     "alreadyGetNum"          = "100"
 -- -     "canRewardNum"           = "15386"
 -- -     "collectNum"             = "15486"
 -- -     "infoDic" = {
 -- -     }
 -- -     "lastRewardMirStoneTime" = "1541567485103"
 -- -     "newRewardNum"           = "20386"
 -- -     "suchDayRewardNum"       = "20386"
 -- - }
 
function MonthCardSpecialView:getInfoCB( dict )
    local tbl = dictToLuaTable(dict)
    dump(tbl, "MonthCardSpecialView:getInfoCB")
    if tbl.canRewardNum and tbl.collectNum and tbl.lastRewardMirStoneTime then
        self.m_canRewardNum = math.max(0, tonumber(tbl.canRewardNum))
        self.m_collectNum = math.max(0, tonumber(tbl.collectNum))
        self.m_lastRewardMirStoneTime = math.floor(tonumber(tbl.lastRewardMirStoneTime) / 1000)
        self.m_suchDayRewardNum = 0
        if tbl.suchDayRewardNum then
            self.m_suchDayRewardNum = tonumber(tbl.suchDayRewardNum) 
        end
        self.m_alreadyGetNum = 0
        if tbl.alreadyGetNum then
            self.m_alreadyGetNum = tonumber(tbl.alreadyGetNum) 
        end
        if tbl.newRewardNum then
            self.m_newRewardNum = tonumber(tbl.newRewardNum)
        end
        self:refreshData()
    end
end

function MonthCardSpecialView:onPaymentBack(  )
    MonthCardController.getInstance():getSpecialMonthCmdInfo()
end

function MonthCardSpecialView:onEnter()
    Dprint("MonthCardSpecialView:onEnter")
    registerScriptObserver(self, self.refreshData, GOLDEXCHANGE_SHOW_COMMAND)
    registerScriptObserver(self, self.getInfoCB, SPECIAL_MONTH_CARD_INFO)
    registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)
    MonthCardController.getInstance():getSpecialMonthCmdInfo()
end

function MonthCardSpecialView:onExit()
    Dprint("MonthCardSpecialView:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_COMMAND)
    CCSafeNotificationCenter:unregisterScriptObserver(self, SPECIAL_MONTH_CARD_INFO)
    CCSafeNotificationCenter:unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function MonthCardSpecialView:onGetRewardClick(  )
    self.m_isGet = true
    self.ui.m_getRewardButton:setEnabled(false)
    MonthCardController.getInstance():getSpecialMonthcardReward()
end

function MonthCardSpecialView:onBuyLibaoClick( )
    LiBaoController.getInstance():callPayment(SPECIAL_MONTH_CARD_ID_QJS, 6)
end

function MonthCardSpecialView:onTouchBegan(x, y)
    Dprint("MonthCardSpecialView:onTouchBegan")
    self.m_touchType = 1
    self.m_startTouchPt = cc.p(x, y)
    return true
end

function MonthCardSpecialView:onTouchMoved(x, y)
    if self.m_touchType == 1 then
        if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > touchDelta then
            self.m_touchType = 0
        end
    end
end

function MonthCardSpecialView:onTouchEnded(x, y)
    if 1 == self.m_touchType and self.ui.spr_bg and not isTouchInside(self.ui.spr_bg, x, y) then
        Dprint("MonthCardSpecialView:onTouchEnded")
        self:onClickClose()
    end
end

return MonthCardSpecialView












