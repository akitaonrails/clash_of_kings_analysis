
local DiamondDiscountView = class("DiamondDiscountView", 
	function()
    return PopupBaseView:create()
	end
	)
DiamondDiscountView.__index =  DiamondDiscountView
local MSG_DiamondDiscountCell_Touched = "MSG_DiamondDiscountCell_Touched"
local MSG_DiamondDiscountCell_AckBuy = "MSG_DiamondDiscountCell_AckBuy"

-- 9200705=疯狂折扣商城
-- 9200706=一次最多同时购买{0}种商品
-- 9200707=今日购买次数已用完
-- 9200708=单次购买物品种类越多，折扣越大！
-- 9200709=您的钻石不足，请前往购买
-- 104932=刷新
-- 9400599=剩余次数：{0}
-- 169941=奖池预览
-- 102148=购买
-- 9200710=请选择需要购买的道具
function DiamondDiscountView:create()
 local view = DiamondDiscountView.new()
    Drequire("game.activity.DiamonDiscount.DiamondDiscountView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
    return false
end

function DiamondDiscountView:initView()
	-- dump("DiamondDiscountView:initView+++")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    CCLoadSprite:call("loadDynamicResourceByName", "activity_res")
    self.DiamondDiscountController = require("game.activity.DiamonDiscount.DiamondDiscountController").getInstance()

    self:setTitleName(getLang("9200705"))
    self.ui.m_tipLabel:setString(getLang("9200715"))  --9200715=购买越多，折扣越大
    self.ui.m_labelRefresh:setString(getLang("104932"))  
    self.ui.m_lableBuy:setString(getLang("102148"))   
    self.ui.m_labelCount:setString(getLang("9400599","0"))   
    self.ui.m_lableRefreshPrice:setString("0")
    self.ui.m_lablePriceNow:setString("0")
    self.ui.m_lablePriceOrg:setString("0")
    self.ui.m_nodeBuyJiaoBiao:setVisible(false)

    self.ui.m_picNode:removeAllChildren()
    local spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
    local icon = CCLoadSprite:call("getSF", "activity_diamond_discount_header.png")
    if icon ~= nil then 
        spr = CCLoadSprite:call("createSprite","activity_diamond_discount_header.png")
    else
        if spr then 
            spr:setPositionY(80)
        end
    end
    self.ui.m_picNode:addChild(spr)

    local ribbonSpr1 = CCLoadSprite:call("getSF", "activity_header_red.png")
    if ribbonSpr1 then
        self.ui.m_newRibbonNode:removeAllChildren()
        self.ui.m_ribbonSpr:setVisible(false)
        local spr1 = CCLoadSprite:call("createSprite","activity_header_red.png")
        local spr2 = CCLoadSprite:call("createSprite","activity_header_red.png")
        spr2:setFlipX(true)
        spr1:setAnchorPoint(cc.p(0, 0.5)) 
        spr2:setAnchorPoint(cc.p(1, 0.5))
        self.ui.m_newRibbonNode:addChild(spr1) 
        self.ui.m_newRibbonNode:addChild(spr2) 
    end

    self:updateDiamond()
    self:update()
    self:addRwdBtnNotice(true)
    utils.attachBackFrom(self,"57296")
    return true
end

function DiamondDiscountView:addRwdBtnNotice(bAdd)
    if self.newIconNode then
        self.newIconNode:removeFromParent()
        self.newIconNode = nil
    end
    if bAdd and self.DiamondDiscountController:hasNewRwdItems() 
        and self.DiamondDiscountController:isCanShowNewItemTip() then 
        self.newIconNode = createUpDownAniIcon(self.ui.m_nodePool, "icon_huodong_new.png", 15, 0)
    end
end

function DiamondDiscountView:update(dt)
    local obj = ActivityController:call("getInstance"):call("getActObj", "57296")
    if obj then
        local endTime = tonumber(obj:getProperty("endTime"))
        local offTime = endTime - getWorldTime()
        if offTime > 0 then
            self.ui.m_timeLabel:setString(format_time(offTime))
        else
            self.ui.m_timeLabel:setString("00:00:00")
        end
    end
end

function DiamondDiscountView:updateDiamond()
    self.ui.m_labelTotalDiamond:setString("0")
    if PlayerInfoController:getCrystalGold() then
        self.ui.m_labelTotalDiamond:setString(CC_CMDITOA(PlayerInfoController:getCrystalGold()))
    end
end

function DiamondDiscountView:updateView()
    self:updateDiamond()
    local buyTimesLeft = tostring(self.DiamondDiscountController.buyTimesLeft)
    local refreshCost = tostring(self.DiamondDiscountController:getRefreshCost())
    local orgCost,nowCost = self.DiamondDiscountController:getOrgNowDiamondCost()
    self.ui.m_labelCount:setString(getLang("9400599",buyTimesLeft))   
    self.ui.m_lableRefreshPrice:setString(refreshCost)
    self.ui.m_lablePriceOrg:setString(orgCost)
    self.ui.m_lablePriceNow:setString(nowCost)
    self.ui:setTableViewDataSource("m_tableView", self.DiamondDiscountController.tblAllMainData)
end

function DiamondDiscountView:onMsgDiamondCellTouched()
    local orgCost,nowCost = self.DiamondDiscountController:getOrgNowDiamondCost()
    local totalDiscount = self.DiamondDiscountController:getTotalDiamondCost()
    self.ui.m_lablePriceOrg:setString(orgCost)
    self.ui.m_lablePriceNow:setString(nowCost)
    self.ui.m_lableJiaoBiaoDiscount:setString("-"..(100-totalDiscount).."%")
    self.ui.m_nodeBuyJiaoBiao:setVisible(orgCost ~= 0)
end

function DiamondDiscountView:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    registerScriptObserver(self, self.updateDiamond, "MSG_REFRESH_CRYSTAL")
    registerScriptObserver(self, self.updateView, "diamondmall.openUI")
    registerScriptObserver(self, self.updateView, "diamondmall.refresh")
    registerScriptObserver(self, self.updateView, "diamondmall.buy")
    registerScriptObserver(self, self.onMsgDiamondCellTouched, MSG_DiamondDiscountCell_Touched)
    registerScriptObserver(self, self.doBuy, MSG_DiamondDiscountCell_AckBuy)
    self.DiamondDiscountController:reqMainData()
end

function DiamondDiscountView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, "MSG_REFRESH_CRYSTAL")
    unregisterScriptObserver(self, "diamondmall.openUI")
    unregisterScriptObserver(self, "diamondmall.refresh")
    unregisterScriptObserver(self, "diamondmall.buy")
    unregisterScriptObserver(self, MSG_DiamondDiscountCell_Touched)
    unregisterScriptObserver(self, MSG_DiamondDiscountCell_AckBuy)
    self.DiamondDiscountController.isNeedShowAnimation = false
end

function DiamondDiscountView:onTouchBegan(x, y)
    return true
end

function DiamondDiscountView:onTouchMoved(x, y)
end

function DiamondDiscountView:onTouchEnded(x, y)
end

function DiamondDiscountView:onPoolBtnClick()
    self:addRwdBtnNotice(false)
    setTimeoutForKey(gtblTimeoutKey.diaDisctNewItem, false)
    local DiamondDiscountController = require("game.activity.DiamonDiscount.DiamondDiscountController").getInstance()
    local dataTbl = DiamondDiscountController:getPoolRewards()
    local view = Drequire("game.activity.DiamonDiscount.DiamondDiscountRewardView"):create(dataTbl, "169941", "9200708")
    PopupViewController:addPopupView(view)
end

function DiamondDiscountView:doBuy()
    local orgCost,nowCost = self.DiamondDiscountController:getOrgNowDiamondCost()
    local myDiamond = PlayerInfoController:getCrystalGold()
    if myDiamond < nowCost then
        local function confirmFunc()
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
            PopupViewController:call("addPopupView", view)
        end
        local dialog = YesNoDialog:call("show", getLang("9200709"), cc.CallFunc:create(confirmFunc))
        dialog:call("setYesButtonTitle", getLang("106228")) --106228=前往
        return
    end
    self.DiamondDiscountController:reqBuy()
end

-- 9200719=重选
-- 9200718=您只选择了{0}件商品，享受{1}折扣，最多能同时选择{2}件商品，享受{3}折扣。
function DiamondDiscountView:onBuyButtonClick()
    if not self.DiamondDiscountController:isCanBuy() then  --9200707=今日购买次数已用完
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200707"))
        return 
    end

    local bNeedTipDialog = false
    local selectedCount = self.DiamondDiscountController:getSelectedCount()
    if selectedCount == 0 then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200710"))
        return 
    elseif selectedCount == 1 then 
        local saveTime = cc.UserDefault:getInstance():getStringForKey("DiamondDiscountView_Tips_Show", "")
        if saveTime ~= "" then
            saveTime = tonumber(saveTime)
            local curTime = getWorldTime()
            if curTime > saveTime then
                bNeedTipDialog = true
            end
        else
            bNeedTipDialog = true
        end
    end

    if bNeedTipDialog then
        local function okChkCallback( )
            local nextTime = getWorldTime() + 24 * 60 * 60
            cc.UserDefault:getInstance():setStringForKey("DiamondDiscountView_Tips_Show", tostring(nextTime))
        end 
        local totalDiscount = self.DiamondDiscountController:getTotalDiamondCost()
        local strDiscount = "-"..(100-totalDiscount).."%"
        local maxSelected = tostring(self.DiamondDiscountController.maxBuyCountOneTime)
        local maxDiscount = self.DiamondDiscountController.tblBuyDiscount[#self.DiamondDiscountController.tblBuyDiscount]
        maxDiscount = "-"..tostring(100-tonumber(maxDiscount)).."%"
        local params = {strTip=getLang("9200718","1",strDiscount,maxSelected,maxDiscount), strOkBtnTxt=getLang("102148"), strCancelBtnTxt=getLang("9200719"),
                        strOKMsgID=MSG_DiamondDiscountCell_AckBuy, strOKMsgKey="", strCallFrom="DiamondDiscountView",onOkChkCallback=okChkCallback}
        local view = Drequire("game.activity.festivalFlopCard.FlopYesNoDialog"):createEx(params)
        PopupViewController:addPopupView(view)
    else
        self:doBuy()
    end
end

function DiamondDiscountView:onRefreshButtonClick()
    local myDiamond = PlayerInfoController:getCrystalGold()
    local refreshCost = tonumber(self.DiamondDiscountController:getRefreshCost())
    if myDiamond < refreshCost then 
        local function confirmFunc()
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
            PopupViewController:call("addPopupView", view)
        end
        local dialog = YesNoDialog:call("show", getLang("9200709"), cc.CallFunc:create(confirmFunc))
        dialog:call("setYesButtonTitle", getLang("106228")) --106228=前往
        return
    end
    self.DiamondDiscountController:reqRefresh()
end

return DiamondDiscountView



