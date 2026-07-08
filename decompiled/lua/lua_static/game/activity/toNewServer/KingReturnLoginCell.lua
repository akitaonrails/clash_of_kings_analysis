
local KingReturnLoginCell = class("KingReturnLoginCell", cc.Layer)

local showNum = 8

function KingReturnLoginCell:create()
    local cell = KingReturnLoginCell.new()
    Drequire("game.activity.toNewServer.KingReturnLoginCell_ui"):create(cell)
    registerTouchHandler(cell)
    cell:setTouchEnabled(true)
    cell:setSwallowsTouches(false)
    return cell
end

function KingReturnLoginCell:ctor()
    self.ctl = ToNewServerController.getInstance().loginCtl
end

function KingReturnLoginCell:onTouchBegan(x, y)
    if self:isVisible(true) and isTouchInside(self.ui.m_bgNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function KingReturnLoginCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    local function callback() self:onClickBtnGet() end

    if self.info.rewardType == 1 then
        local rwdData = GlobalData:call("getCachedRewardData", tostring(self.info.rewardId))
        rwdData = arrayToLuaTable(rwdData)
        if #rwdData > 0 then  
            -- myRequire("game.CommonPopup.RewardShowView")
            -- local function callback() ToNewServerController.getInstance():getOfflineReward() end
            -- local canGet = not self.info.hasGet
            -- local view = RewardShowView.create(rwdData, getLang(self.info.mainTitle), canGet, callback)
            -- PopupViewController:call("addPopupView", view)
            local paras = {}
            local data = {}
            for _, rwd in ipairs(rwdData) do
                if rwd.type ~= "5" then
                    table.insert(data, rwd)
                end
            end

            paras.sourceData = data
            paras.canGet = not self.info.hasGet
            paras.callback = callback
            paras.gold = self.rewardGold
            paras.title = self.info.mainTitle
            paras.type = "reward"
            local view = Drequire("game.activity.toNewServer.KingReturnLibaoView"):create(paras)
            PopupViewController:call("addPopupView", view)
        end
    else
        local paras = {}
        local sourceData = {}
        local solts = splitString(self.info.item, "|")
        local items = {}
        for _, solt in ipairs(solts) do
            local t = splitString(solt, ";")
            if table.getn(t) == 2 then
                table.insert(items, {id = t[1], num = t[2]})
            end
        end
        for index, item in ipairs(items) do
            table.insert(sourceData, { ["type"]= "7", value = item})
        end
        paras.sourceData = sourceData
        paras.oldprice = self.info.oldprice
        paras.dollar = self.info.dollar
        paras.product_id = self.info.product_id
        paras.gold = self.info.gold_doller
        paras.canGet = not self.info.hasGet
        paras.callback = callback
        paras.title = self.info.mainTitle
        paras.type = "package"
        local view = Drequire("game.activity.toNewServer.KingReturnLibaoView"):create(paras)
        PopupViewController:call("addPopupView", view)
    end
end

function KingReturnLoginCell:onEnterFrame()
    local endTime = ToNewServerController.getInstance().endTime
    local now = getTimeStamp()
    if endTime - now > 0 then
        self.ui.m_timeLabel:setString(format_time(endTime - now))
    else
        CCSafeNotificationCenter:postNotification("close_KingReturnView")
    end
end

function KingReturnLoginCell:getOfflineReward()
    if self.info.rewardType == 1 then
        self.info.hasGet = true
        self.ui.m_getBtn:setVisible(false)
        self.ui.m_selloutNode:setVisible(true)

        self.ctl.tipsNum = self.ctl.tipsNum - 1
        CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
    end
end

function KingReturnLoginCell:payFinished(ref)
    local id = ref and ref:getCString()
	if id then
        if self.info.exchangeId == id then
            self.info.hasGet = true
            self.ui.m_getBtn:setVisible(false)
            self.ui.m_selloutNode:setVisible(true)

            self.ctl.tipsNum = self.ctl.tipsNum - 1
            CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
        end
    end
end

function KingReturnLoginCell:onEnter()
    self:onEnterFrame()
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false))
    registerScriptObserver(self, self.getOfflineReward, 'kingReturnOfflineReward')
    registerScriptObserver(self, self.getRewardData, MSG_GET_REWARD_DETAIL_BACK)
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function KingReturnLoginCell:onExit()
    unregisterScriptObserver(self, 'kingReturnOfflineReward')
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.entry then self:getScheduler():unscheduleScriptEntry(self.entry) end
end

function KingReturnLoginCell:refreshCell(info, idx)
    self.info = info
    self.idx = idx

    self.ui.m_mainTitle:setString(getLang(info.mainTitle))
    self.ui.m_desTitle:setString(info.desc)
    self.ui.m_timeTitle:setString(getLang("108659"))
   
    local bgPath = "BG_Guozhan_ad_dljl"
    if idx == 1 then bgPath = "BG_Guozhan_ad_xslb" end
    
    local bg = CCLoadSprite:createSprite(bgPath .. ".png")
    bg:ignoreAnchorPointForPosition(true)
    self.ui.m_bgNode:removeAllChildren()
    self.ui.m_bgNode:addChild(bg)
    self.ui.m_selloutNode:setVisible(self.info.hasGet)

    self.items = {}
    if info.rewardType == 1 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("137702"))
        self.ui.m_getBtn:setVisible(not self.info.hasGet)
        self.ui.m_reduceNode:setVisible(false)
        self.ui.m_desLabel:setString(getLang("103672"))
        self.ui.m_selloutTitle:setString(getLang("101312"))

        local rwdData = GlobalData:call("getCachedRewardData", tostring(self.info.rewardId))
        rwdData = arrayToLuaTable(rwdData)
        -- dump(rwdData, "rwdData")
        
        self.rewardGold = 0
        for _, rwd in ipairs(rwdData) do
            if rwd.type == "5" then
                self.rewardGold = self.rewardGold + atoi(rwd.value)
                self.ui.m_getGoldNumText:setString(rwd.value)
            elseif rwd.type == "7" and #self.items < 8 then
                table.insert(self.items, rwd.value)
            end
        end
    else
        -- 消费价格
        local oldPrice = LuaController:call("getDollarString", self.info.oldprice, "")
        self.ui.m_oldDownPriceLabel:setString(oldPrice)
        local curPrice = LuaController:call("getDollarString", self.info.dollar, self.info.product_id)
        self.ui.m_newDownPriceLabel:setString(curPrice)
        self.ui.m_getBtn:setVisible(not self.info.hasGet)
        self.ui.m_getGoldNumText:setString(self.info.gold_doller)
        self.ui.m_reduceNode:setVisible(true)
        self.ui.m_desLabel:setString(getLang("101237"))

        local solts = splitString(self.info.item, "|")
        for _, solt in ipairs(solts) do
            local t = splitString(solt, ";")
            if table.getn(t) == 2 and #self.items < 8 then
                table.insert(self.items, {id = t[1], num = t[2]})
            end
        end
    end

    self.ui.m_itemNode:removeAllChildren()
    self:showItems()
end

function KingReturnLoginCell:showItems()
    local width = 50
    local height = 68
    local interval = 20
    
    for index, data in ipairs(self.items) do
        local node = cc.Node:create()
        
        local color = math.tonumber(CCCommonUtilsForLua:call("getPropById", data.id, "color"))
        local bgPicName = CCCommonUtilsForLua:call("getToolBgByColor", color)
        local bg = CCLoadSprite:createSprite(bgPicName)
        CCCommonUtilsForLua:setSpriteMaxSize(bg, width, true)
        bg:ignoreAnchorPointForPosition(true)
        bg:setAnchorPoint(ccp(0, 0))

        local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", data.id, "icon")
        local icon = CCLoadSprite:createSprite(iconName .. ".png", CCLoadSpriteType.CCLoadSpriteType_GOODS)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, width, true)
        icon:ignoreAnchorPointForPosition(true)
        icon:setAnchorPoint(ccp(0, 0))
        
        local numBg = CCLoadSprite:createSprite("W_tongyongjianbian01.png")
        numBg:setColor(cc.c3b(0, 0, 0))
        numBg:setScale(0.8, 0.8)
        numBg:ignoreAnchorPointForPosition(true)
        numBg:setAnchorPoint(ccp(0, 0))
        
        local numLabel = cc.Label:createWithSystemFont(data.num, "Helvetica", 16, cc.size(0.0,0))
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(width, 0)
        numLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)

        node:addChild(bg)
        node:addChild(icon)
        node:addChild(numBg)
        node:addChild(numLabel)

        local y = index > 4 and 0 or 68
        index = index > 4 and index - 4 or index
        local x = (index - 1) * (width + interval)
        node:setPosition(x, y)
        node:ignoreAnchorPointForPosition(true)
        self.ui.m_itemNode:addChild(node)
    end
end

function KingReturnLoginCell:getRewardData()
    if self.info.rewardType == 1 then
        local rwdData = GlobalData:call("getCachedRewardData", tostring(self.info.rewardId))
        rwdData = arrayToLuaTable(rwdData)
        -- dump(rwdData, "rwdData")
        
        self.rewardGold = 0
        for _, rwd in ipairs(rwdData) do
            if rwd.type == "5" then
                self.rewardGold = self.rewardGold + atoi(rwd.value)
                self.ui.m_getGoldNumText:setString(rwd.value)
            elseif rwd.type == "7" and #self.items < 8 then
                table.insert(self.items, rwd.value)
            end
        end
        self:showItems()
    end
end

function KingReturnLoginCell:onClickBtnGet()
    if self.info.rewardType == 1 then
        self.info.hasGet = true
        self.ui.m_getBtn:setVisible(false)
        self.ui.m_selloutNode:setVisible(true)
        ToNewServerController.getInstance():getOfflineReward()
    else
        local newData = {
            id = self.info.id,
            type = self.info.type,
            gold_doller = self.info.gold_doller,
            dollar = self.info.dollar,
            name_doller = self.info.name_doller,
            gift = self.info.gift,
            item = self.info.item,
            percent = self.info.percent,
            oldprice = self.info.oldprice,
            product_id = self.info.product_id,
        }
        local dict = luaTableToDict(newData)
        local goldExchangeItem = GoldExchangeItem:call("create1", dict)
        PayController:call("getInstance"):call("callPayment", goldExchangeItem)
        -- LuaController:call("callPayment", self.info.id)
    end
end

return KingReturnLoginCell

