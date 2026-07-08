local AllStoreTreasureCell = class("AllStoreTreasureCell", function()
    return cc.Layer:create()
end)

AllStoreTreasureCell.__index = AllStoreTreasureCell
function AllStoreTreasureCell:create(idx)
	MyPrint("AllStoreTreasureCell:create1111")
    local ret = AllStoreTreasureCell.new()
    require("game.shop.treasureShop.AllStoreTreasureCell_ui"):create(ret)
    return ret
end

function AllStoreTreasureCell:refreshCell(info , idx)
    dump(info, "AllStoreTreasureCell:refreshCell+++")
	self.m_info = info
    self.ui.m_iconNode:removeAllChildren()
	self.m_itemId = tostring(info.m_item_id) 
	local iconStr = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "icon") .. ".png"
	spr = CCLoadSprite:call("createSprite", iconStr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
	self.ui.m_iconNode:addChild(spr)
	local name = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "name")
	self.ui.m_nameLabel:setString(getLang(name))
	-- self.m_curTimes = tonumber(info.curTimes)
	-- self.m_limitTimes = tonumber(info.limitTimes)
	-- self.m_requireLv = tonumber(info.requireLv)

	self.m_info.hasBuyNum = self.m_info.m_totalBuy 
    self.m_info.canBuyNum = self.m_info.m_buy_times_refresh_count
    if self.m_info.m_buy_times_daily > 0 then
        self.m_info.hasBuyNum = self.m_info.m_todayBuy
        self.m_info.canBuyNum = self.m_info.m_buy_times_daily
    end



    -- 显示购买数量信息
    if self.m_info.canBuyNum > 0 then
        self.ui.m_numNode:setVisible(true)
        self.ui.m_lLabel:setString(self.m_info.hasBuyNum)
        self.ui.m_rLabel:setString(self.m_info.canBuyNum)
        self.ui.m_lineLabel:setString('/')
    else
        self.ui.m_numNode:setVisible(false)
    end
    self.ui.m_buyNumLabel:setString(self.m_info.m_value_item_num)
    if tonumber(TreasureFamManager.m_maxLevel) < tonumber(self.m_info.m_fam_limit) then
        self.ui.m_noLabel:setVisible(true)
        self.ui.m_noLabel:setString(getLang("4512055", self.m_info.m_fam_limit))
        self.ui.m_btnGreenNode:setVisible(false)
        self.ui.m_buyButton:setEnabled(false)
        self.ui.m_tipSpr:setVisible(false)
        CCCommonUtilsForLua:call("setSpriteGray", spr, true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_colorSprite, true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_nameLabel, true)
    else 
        if self.m_info.canBuyNum > 0 and self.m_info.hasBuyNum >= self.m_info.canBuyNum then
            self.ui.m_buyButton:setEnabled(false)
            self.ui.m_tipSpr:setVisible(false)
            CCCommonUtilsForLua:call("setSpriteGray", spr, true)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_colorSprite, true)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_nameLabel, true)
        else
            self.ui.m_noLabel:setVisible(false)
            self.ui.m_btnGreenNode:setVisible(true)
            self.ui.m_buyButton:setEnabled(true)
            self.ui.m_tipSpr:setVisible(true)
            CCCommonUtilsForLua:call("setSpriteGray", spr, false)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_colorSprite, false)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_nameLabel, false)
        end
    end
    --每日刷新
    if tonumber(self.m_info.m_times_refresh) == 1 then 
        self.m_endTime = self.m_info.m_beginTime/1000 + 3600*24
        local now = getTimeStamp()
        for i=1, 10000 do
            if self.m_endTime < now then
                self.m_endTime = self.m_endTime + 3600*24
            else 
                break   
            end
        end
        self.ui.m_dayTimeNode:setVisible(true)
        self.ui.m_topLightSpr:setColor(cc.c3b(138,62,251)) --紫色
        self.ui.m_topLightSpr1:setColor(cc.c3b(138,62,251))
        self.ui.m_bottomLightSpr:setColor(cc.c3b(138,62,251))
        self.ui.m_bottomLightSpr1:setColor(cc.c3b(138,62,251))
        local par1 = ParticleController:call("createParticle", "TravelBusiness")
        par1:setContentSize(cc.size(1000, 1000))
        self.ui.m_parNode:addChild(par1)
    else
        self.ui.m_dayTimeNode:setVisible(false)
    end
    self.ui.m_buyNumLabel:setString(self.m_info.m_value_item_num)
    self.ui.m_buyNumLine:setString("________")
    if tonumber(self.m_info.m_value1_a) > 0 then
        self.ui.m_buyNumLine:setVisible(true)
        self.ui.m_buyNumFakeLabel:setString(self.m_info.m_value1_a)
        self.ui.m_buyNumFakeLabel:setVisible(true)
        self.ui.m_buyNumFakeLabel:setPositionY(10)
        self.ui.m_buyNumLabel:setPositionY(-10)
    else
        self.ui.m_buyNumLine:setVisible(false)
        self.ui.m_buyNumFakeLabel:setVisible(false)
        self.ui.m_buyNumFakeLabel:setPositionY(0)
        self.ui.m_buyNumLabel:setPositionY(0)
    end
end

function AllStoreTreasureCell:onEnter(  )
    if tonumber(self.m_info.m_times_refresh) == 1 then 
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    end
end

function AllStoreTreasureCell:onExit( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

function AllStoreTreasureCell:onEnterFrame(dt)
    local now = getTimeStamp()
    local remainTime = self.m_endTime - now
    if remainTime > 0 then
        self.ui.m_dayTimeLabel:setString(CC_SECTOA(remainTime))
    else 
        self.m_endTime = self.m_endTime + 3600*24
    end
end

function AllStoreTreasureCell:onBuyButtonClick(  )
	-- TreasureFamManager:buyItems(self.m_itemId, num)
	-- local params = {}
	-- params.itemId = self.m_itemId
	-- params.maxNum = self.m_buyLeft
	-- params.messagePosted = ""
	-- params.singlePoint = self.m_nowValue
	-- params.moneyIcon = "Contribution_icon1.png"




    local info = self.m_info
    local shopData = info

    dump(shopData.hasBuyNum, "hasBuyNum")
    dump(shopData.canBuyNum, "canBuyNum")

    local comumeItemID = tonumber(shopData.m_value_item)
    local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
    if tinfo == nil then
        return
    end
    local price = tonumber(shopData.m_value_item_num)
    local count = tinfo:call("getCNT")
    local maxBuyMoney = math.max(1, math.floor(count / price))

    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
    local params = {}
    params.itemId = shopData.m_item_id
    params.maxNum = (shopData.canBuyNum > 0) and (shopData.canBuyNum - shopData.hasBuyNum) or 20000
    params.maxNum = math.min(params.maxNum, maxBuyMoney)
    params.messagePosted = "TreasureFam_BuyConfirm"
    params.priceType = comumeItemID
    params.singlePoint = price
    params.moneyIcon = CCCommonUtilsForLua:call("getIcon", tostring(shopData.m_value_item))
    params.id = shopData.m_id
    dump(params, "dfsdhrt")
    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
end


return AllStoreTreasureCell