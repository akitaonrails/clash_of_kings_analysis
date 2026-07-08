
local superClass = require("game.WelfareIntegrate.monthCard.MonthCardSpecialView")
local MonthCardSpecialViewV1 = class("MonthCardSpecialViewV1", superClass)
MonthCardSpecialViewV1.__index = MonthCardSpecialViewV1

local SPECIAL_MONTH_CARD_INFO = "miraclestone.data"
local touchDelta = 100
------------------------------------------ MonthCardSpecialViewV1：主界面 Start --------------------------------------------
-- function MonthCardSpecialViewV1:create(info)
--     local view = MonthCardSpecialViewV1.new()
--     Drequire("game.WelfareIntegrate.monthCard.MonthCardSpecialView_ui"):create(view, 0, nil, "MonthCardSpecialViewV1.ccbi")
--     if view:initView(info) == false then
--         return nil
--     end
--     return view
-- end

function MonthCardSpecialViewV1:initView(info)
    superClass.initView(self,info)

    utils.getExtendClass( 'adaptPadPopView',true ):create(self.ui.spr_bg,self,10)
end

function MonthCardSpecialViewV1:refreshView( info )
    self.m_info = info.data[1]
    if not self.m_info.goldItem then
        return false
    end
    local td = require("game.LiBao.MonthCard.MonthCardController").getInstance():getReturnPerStoneData()
    utils.dump(td,"MonthCardSpecialViewV1:refreshView,,,")
    -- dump(self.m_info.goldItem, "MonthCardSpecialViewV1:initView goldItem")
    -- dump(self.m_info.monthData, "MonthCardSpecialViewV1:initView monthData")
    -- dump(self.m_info.monthData.rewards, "MonthCardSpecialViewV1:initView monthData rewards")
    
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
    local textArr = {
        table.concat({"<s 12><c 808080FF>" , "◆", getLang("9000056")}),
        table.concat({"<s 12><c 808080FF>" , "◆", getLang("9000057")}),
        table.concat({"<s 12><c 808080FF>" , "◆", getLang("9000058")}),
        table.concat({"<s 12><c 808080FF>" , "◆", getLang("350385")}),
    }
    local nodeSize = self.ui.m_desNode:getContentSize()
    local tDescLabel = IFHyperlinkText:call("create",table.concat(textArr,'\n'), nodeSize, false, false)
    tDescLabel:setAnchorPoint(cc.p(0, 0))
    local layoutSize = tDescLabel:getLayoutSize()
    local scrollView = cc.ScrollView:create()
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setContentSize(layoutSize)
	scrollView:setViewSize(nodeSize)
    scrollView:addChild(tDescLabel)
    scrollView:setContentOffset(cc.p(0, nodeSize.height-layoutSize.height))
    scrollView:setAnchorPoint(cc.p(0, 1))
    self.ui.m_desNode:removeAllChildren()
    self.ui.m_desNode:addChild(scrollView)

    local dateLabelTxt6 = table.concat({'<s 24><c ecdcaaff>', getLang("9000068", "  <s 24><c ffea00ff>" .. self.m_newRewardNum)})
    local dateLabel6 = IFHyperlinkText:call("create", dateLabelTxt6, self.ui.node_buttom:getChildByTag(9):getContentSize(), true, false)
    dateLabel6:setAnchorPoint(cc.p(0, 0.5))
    self.ui.node_buttom:getChildByTag(9):removeAllChildren()
    self.ui.node_buttom:getChildByTag(9):addChild(dateLabel6)

    -- dateLabel6:setVisible(false)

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
    else
        self.ui.m_buyLibaoButton:setVisible(false)
        self.ui.txt_value1:setVisible(false)
        self.ui.node_buttom:getChildByTag(6):setVisible(false)
        self.ui.node_buttom:getChildByTag(9):setVisible(false)
        if self.payButton then
            self.payButton:setVisible(false)
            self.payButton:setString("",false)
        end 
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
    -- 350383=历史获得的奇迹石总量：{0}
    local dateLabel8 = IFHyperlinkText:call("create","<s 18><c ecdcaaff>"..getLang("350383", "  <s 18><c ffea00ff>" .. atoi(self.stoneSumNum)),self.ui.node_middle:getChildByTag(7):getContentSize(), true, false)
    dateLabel7:setAnchorPoint(cc.p(0.5, 0.5))
    self.ui.node_middle:getChildByTag(7):removeAllChildren()
    self.ui.node_middle:getChildByTag(7):addChild(dateLabel8)    
    local dateLabel9 = IFHyperlinkText:call("create","<s 18><c ecdcaaff>"..getLang("350384", "  <s 18><c ffea00ff>" .. string.format("%.3f",atoi(self.returnPer)*100)),self.ui.node_middle:getChildByTag(8):getContentSize(), true, false)
    dateLabel7:setAnchorPoint(cc.p(0.5, 0.5))
    self.ui.node_middle:getChildByTag(8):removeAllChildren()
    self.ui.node_middle:getChildByTag(8):addChild(dateLabel9)
end 
 
function MonthCardSpecialViewV1:getInfoCB( dict )
    local tbl = dictToLuaTable(dict)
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

        if tbl.stoneSumNum then
            self.stoneSumNum = tonumber(tbl.stoneSumNum)
        end
        if tbl.returnPer then
            self.returnPer = tonumber(tbl.returnPer)
        end
        if tbl.returnExchangeIds then
            self.returnExchangeIds = tostring(tbl.returnExchangeIds)
        end
        
        if tbl.isBoughtMirStoneVIP then
            self.isBoughtMirStoneVIP = tonumber(tbl.isBoughtMirStoneVIP) == 1
        end

        self:refreshData()
    end
end

return MonthCardSpecialViewV1












