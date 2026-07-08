-- 新怀旧首充57759
local SelectedGiftView = class("SelectedGiftView", function() return PopupBaseView:create() end)
local SelectedGiftCell = class("SelectedGiftCell", cc.TableViewCell)
SelectedGiftView.__index =  SelectedGiftView

function SelectedGiftView:create(viewSize)
    local view = SelectedGiftView.new()
    local size = GlobalDataCtr.getContentSizeByCokPayment(view)
    view.m_viewSize = size
    GlobalDataCtr.LoadLayerByCokPayment("game.WelfareIntegrate.SelectedGift.SelectedGiftView_ui", view, 1, size, 66, "m_viewLayer")
    UiCompoentControoller.layer:setBullionPaymentTittleView(true)
    if view:initView() then
        return view
    end
    return false
end

function SelectedGiftView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "SelectedGift_face")
    self.m_packList = {}
    self.m_giftRewardList = {}
    self.itemCellArr = {}
    self.ctrl = require("game.WelfareIntegrate.SelectedGift.SelectedGiftController").getInstance()
    local size = self.m_viewSize or self:getContentSize()
    self.m_payNode = Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self, ccp(0, size.height - 66))
   
    self.ui.m_titleTxt:setString(getLang('177175'))
    self.ui.m_infoText:setString(getLang('177176'))
    self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx)return self:cellSizeForTable(tab, idx)end,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx)return self:tableCellAtIndex(tab, idx)end,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab)return self:numberOfCellsInTableView(tab)end,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_infoList:addChild(self.m_tableView)

    self.actObj = ActivityController:call("getActObj", tostring(self.ctrl:getActId()))
	self.m_showEndTime = 0
	if self.actObj then
		self.m_showEndTime = tonumber(self.actObj:getProperty("endTime"))
	end
    self:updateTime()
    return true
end

function SelectedGiftView:onCleanup()
    UiCompoentControoller.layer:setBullionPaymentTittleView(false)
end 

function SelectedGiftView:refreshView()
    self.m_packList = self.ctrl:getPackList()
    self.m_giftRewardList = self.ctrl:getGiftRewardList()
    self.m_tableView:reloadData()
end

function SelectedGiftView:refreshCellInfo(chooseIndex)
    self.m_packList = self.ctrl:getPackList()
    self.m_giftRewardList = self.ctrl:getGiftRewardList()
    for index, node in ipairs(self.itemCellArr) do
        if index == chooseIndex then
            local itemData =  self.m_packList[index]
            local rewardData = self.m_giftRewardList[itemData.exchangeId]
            node:refreshCell(itemData,rewardData,index - 1)
            break
        end
    end
end

function SelectedGiftView:updateTime()
    if not self.m_showEndTime then return end
    local now = LuaController:call("getWorldTime")
	local leftTime =  self.m_showEndTime - now
	if leftTime > 0 then
        self.ui.m_timeLable:setString(CC_SECTOA(leftTime))
	else
        self.ui.m_timeLable:setString("00:00:00")
        if self.entry ~= nil then 
            unscheduleLuaScriptFunc(self.entry)
        end
        self.entry = nil
        self:closeSelf()
	end
end

function SelectedGiftView:paySuccess()
    self.ctrl:parseRewardData()
    self:refreshView()
end

function SelectedGiftView:onEnter()
	UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshView, "MSG_SELECTGIFT_DATABACK")
    -- registerScriptObserver(self, self.refreshCellInfo, "MSG_SELECTGIFT_CHOOSEBACK")
    registerScriptObserver(self, self.refreshView, "MSG_SELECTGIFT_REWARDGETED")
    gNotifierCenter:listen("MSG_SELECTGIFT_CHOOSEBACK", self.refreshCellInfo, self)
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    self.ctrl:reqData()
    -- UIComponent:call("hideReturnBtn")
end

function SelectedGiftView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "MSG_SELECTGIFT_DATABACK")
    -- unregisterScriptObserver(self, "MSG_SELECTGIFT_CHOOSEBACK")
    gNotifierCenter:ignore("MSG_SELECTGIFT_CHOOSEBACK", self.refreshCellInfo, self)
    if self.entry ~= nil then 
		unscheduleLuaScriptFunc(self.entry)
	end
end 

function SelectedGiftView:cellSizeForTable(table, idx)
    return 640, 370
end

function SelectedGiftView:tableCellAtIndex(tab, idx)
	if idx >= #self.m_packList then return end

    local luaIndex  = idx +1 
	local itemData =  self.m_packList[luaIndex]
    local rewardData = self.m_giftRewardList[itemData.exchangeId]
	local cell = tab:dequeueCell()
	if not cell then
		cell = SelectedGiftCell:create(itemData,rewardData,idx) --默认为0
	end
    if self.itemCellArr[luaIndex] then
        self.itemCellArr[luaIndex] = {}
    end
    self.itemCellArr[luaIndex] = cell
	cell:refreshCell(itemData,rewardData,idx)
	return cell
end

function SelectedGiftView:numberOfCellsInTableView(table)
    return #self.m_packList or 0
end
------------------------SelectedGiftCell-----------------------------
local itemCount = 6
function SelectedGiftCell:create(data,rewardData,idx)
    local node = SelectedGiftCell.new()
    if (node:initNode(data,rewardData, idx)) then
        return node
    end
end

function SelectedGiftCell:initNode(data,rewardData, idx)
    local ccbUri = "SelectedGiftCell.ccbi"
    local proxy = cc.CCBProxy:create()
    local node = CCBReaderLoad(ccbUri, proxy, self)
    self:addChild(node)
    self.typeArr = string.split(rewardData.type,"|")
    self.ctrl = require("game.WelfareIntegrate.SelectedGift.SelectedGiftController").getInstance()
    self.m_payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.m_priceText ,hideNodeName = "m_priceText",parent = self,fontSize = 18})
    self:refreshCell(data,rewardData,idx)
    return true
end

function SelectedGiftCell:refreshCell(data, rewardData,idx)
    self.m_giftId = data.exchangeId
    self.slots = rewardData.slots
    self.groupIndex = idx + 1
    
    local canBuyTimes = tonumber(data.limitTimes) - tonumber(data.buyTimes)
    self.m_buyCountText:setString(getLang("9461106",canBuyTimes)) -- 剩余购买次数
    self.m_grayLayer:setVisible(tonumber(canBuyTimes) <= 0)
    self.m_getBtn:setEnabled(tonumber(canBuyTimes) > 0)

    local sf = CCLoadSprite:call("getSF","selectedGift_cell"..data.order_type..".png")
    local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(data.exchangeId)
    if table.isNilOrEmpty(exchangeData) or canBuyTimes <= 0 then
        self.m_percentNode:setVisible(false)
        self.m_priceText:setString(getLang('9461651'))
        sf = CCLoadSprite:call("getSF","selectedGift_cell5.png")
    else
        local newPrice = LuaController:call("getDollarString", exchangeData.dollar, exchangeData.product_id)
        self.m_priceText:setString(newPrice)
        if self.m_payButton then 
            local bullionPrice = math.ceil(tonumber(exchangeData.dollar or 0))
            self.m_payButton:setString(bullionPrice)
        end
        self.m_rateText:setString(exchangeData.percent .. "%")
        self.m_lbDesc:setString(getLang(exchangeData.name))
    end
    self.m_cellBg:setSpriteFrame(sf)
    self:refreshReward(rewardData,canBuyTimes)
end

function SelectedGiftCell:refreshReward(rewardData,canBuyTimes)
    for i = 1, itemCount do
        local itemType = self.typeArr[i]
        local node = self["m_choose"..i]
        self["m_spCheck"..i]:setVisible(canBuyTimes <= 0)
        self["m_changeBtn"..i]:setVisible(false)
        self["m_iconNode"..i]:removeAllChildren()
        local data = rewardData.rewardList[i]
        if tonumber(data.itemId) > 0 then
            local itemData = {itemId = tostring(data.itemId), type = 0,num = data.num}
            LibaoCommonFunc.createItemInfoShow(itemData, self["m_iconNode"..i], 80, nil, self["m_countText"..i], nil, true)
            self["m_addIcon"..i]:setVisible(false)
            self["m_itemNode"..i]:setVisible(true)
            self["m_chooseBtn"..i]:setVisible(false)
            if itemType == "1" then
                -- self["m_changeBtn"..i]:setEnabled(canBuyTimes > 0)
                self["m_changeBtn"..i]:setVisible(canBuyTimes > 0)
            end
        else
            self["m_addIcon"..i]:setVisible(true)
            self["m_itemNode"..i]:setVisible(false)
            self["m_chooseBtn"..i]:setVisible(true)
        end
    end
end

function SelectedGiftCell:onClickChoose(pSender, event)
    local tag = pSender:getTag()
    local optionData = self.slots[tag]
    if not optionData then return end

    -- 查找当前已选道具在options中的位置，作为默认选中项
    local chooseIndex = 1
    local giftData = self.ctrl.m_giftRewardList[self.m_giftId]
    if giftData and giftData.rewardList and giftData.rewardList[tag] then
        local curReward = giftData.rewardList[tag]
        for i, opt in ipairs(optionData.options) do
            if opt.itemId == curReward.itemId and opt.num == curReward.num then
                chooseIndex = i
                break
            end
        end
    end

    local params = {}
    params.rewardData = optionData.options
    params.itemIndex = tag
    params.exchangeId = self.m_giftId
    params.groupIndex = self.groupIndex
    params.chooseIndex = chooseIndex
    local view = Drequire("game.WelfareIntegrate.SelectedGift.SelectGiftChoiceView"):create(params)
    if view then 
        PopupViewController:addPopupView(view)
    end
end

function SelectedGiftCell:onClickReward(pSender, event)
    local canBuy = self.ctrl:getIsCanByGift(self.m_giftId)
    if not canBuy then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("175205"))
        return 
    end
    self.m_getBtn:setEnabled(false)
    self.ctrl:saveBuyGiftReward(self.m_giftId)
    LiBaoController.getInstance():callPayment(self.m_giftId)
end

return SelectedGiftView
