local FlowerSendCell = class("FlowerSendCell", cc.Layer)

function FlowerSendCell:create(data)
    local node = FlowerSendCell.new(data)
    if node:initNode() then
        return node
    end
end

function FlowerSendCell:ctor()
    self.data = data
end

function FlowerSendCell:initNode()
    local proxy = cc.CCBProxy:create()
    local ccbUri = "ccbi/UseToolCell_lua.ccbi"
    local node = CCBReaderLoad(ccbUri, proxy, self)
    self:addChild(node)

    self.m_buyBtn:setSwallowsTouches(false)
    self.m_useBtn:setSwallowsTouches(false)

    return true
end

function FlowerSendCell:setData(info, idx)
    local itemId = atoi(info.itemId)
    self.dialogs = info.dialogs
    self.itemId = itemId
    self.beauty = info.beauty
    self.m_des2Label:setString("")

    local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", itemId)
    local name = toolInfo:call("getName")
    local num = toolInfo:call("getCNT")
    local descDialog = self.dialogs and self.dialogs[1]
    local desc = getLang( descDialog or "142600035", CC_CMDITOA(self.beauty))
    self.m_nameLabel:setString(name)
    self.m_desLabel:setString(desc)
    self.m_numLabel:setString(tostring(num))

    self.m_price = toolInfo:getProperty("price")
    local itemId = toolInfo:getProperty("itemId")
    CCCommonUtilsForLua:createGoodsIcon(itemId, self.m_picNode, CCSizeMake(90, 90))

    self.m_inBtnGoldNum:setString(CC_CMDITOA(self.m_price))
    CCCommonUtilsForLua:setButtonTitle(self.m_useBtn, getLang("102137"))
    CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, "")
    self.m_btnMsgLabel:setString(getLang("104906"))
    self.m_goldSp:setVisible(true)


    if num > 0 then
        self.m_buyNode:setVisible(false)
        self.m_buyBtn:setEnabled(false)
        self.m_useBtn:setVisible(true)
        self.m_useBtn:setEnabled(true)
    else
        self.m_buyNode:setVisible(true)
        self.m_buyBtn:setEnabled(true)
        self.m_useBtn:setVisible(false)
        self.m_useBtn:setEnabled(false)
    end

    --礼包道具
    if self.m_price == 0 then
        self.m_btnMsgLabel:setString("")
        self.m_goldSp:setVisible(false)
        self.m_inBtnGoldNum:setString("")
        CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, getLang("102153"))
    end
     if info.isOver then
        self.m_buyBtn:setEnabled(info.isOver == false)
        self.m_useBtn:setEnabled(info.isOver == false)
     end
end

function FlowerSendCell:onClickUseBtn()
    local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", self.itemId)
    local cnt = toolInfo:call("getCNT")
    
    if cnt == 1 then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(self.itemId), "itemId")
        dict:setObject(CCInteger:create(1), "count")
        CCSafeNotificationCenter:postNotification("MSG.FLOWER.SEND", dict)
    else
        local descDialog = self.dialogs and self.dialogs[1]
        local ToolNumSelectView = Drequire("game.CommonPopup.ToolNumSelectView")
        local view = ToolNumSelectView:create(self.itemId, cnt, nil, ToolType.Flower, descDialog or "42600056" , "164252" , 1, "MSG.FLOWER.SEND" , self.beauty)
        PopupViewController:addPopupView(view)
    end

    if cnt <= 0 then
        self.m_useBtn:setVisible(false)
        self.m_useBtn:setEnabled(false)
        self.m_buyNode:setVisible(true)
        self.m_buyBtn:setEnabled(true)
    end
end

function FlowerSendCell:onClickBuyBtn()
    --礼包道具
    if self.m_price == 0 then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
        if view then PopupViewController:addPopupView(view) end
        -- ActivityController.getInstance():call("showEnterViewByType", "gift_pop")
        return
    end

    local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua", self.itemId)
    local p = self.m_picNode:convertToWorldSpace(ccp(-55, -55))
    local url = CCCommonUtilsForLua:call("getIcon", tostring(info:getProperty("itemId")))
    local title = info:call("getName")
    local descDialog = self.dialogs and self.dialogs[1]
    local des = getLang(descDialog or "142600035", CC_CMDITOA(self.beauty))
    local price = info:getProperty("price")
    local color = info:getProperty("color")
    local function onYes(pObj) self:onYes(pObj) end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onYes)
    
    local dialog = StoreBuyConfirmDialog:call("showForLua2", url, title, des, price, color, handler, p, WorldResourceType.Gold)
    if dialog then
        local gold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
        local maxNum = math.floor(gold / price)
        maxNum = math.max(1, maxNum)
        dialog:call("showSliderBar", maxNum)
    end
end

function FlowerSendCell:onYes(pObj)
    local num = 1
    if (pObj) then
        local cInt = tolua.cast(pObj, "CCInteger")
        if (cInt) then num = cInt:getValue() end
    end

    CCSafeNotificationCenter:call("postNotification", "buy.confirm.ok.without.tween")

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.itemId), "itemId")
    dict:setObject(CCInteger:create(num), "count")
    CCSafeNotificationCenter:postNotification("MSG.FLOWER.BUY", dict)
end

return FlowerSendCell