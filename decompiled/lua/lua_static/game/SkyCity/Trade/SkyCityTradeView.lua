-- 家园-交易
local SkyCityTradeView = class("SkyCityTradeView",
function()
    return PopupBaseView:create()
end
)

function SkyCityTradeView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_trade_face")
    local view = SkyCityTradeView.new()
    Drequire("game.SkyCity.Trade.SkyCityTradeView_ui"):create(view, 1)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SkyCityTradeView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon_middle")
    self.ctl = require("game.SkyCity.Trade.SkyCityTradeController").getInstance()

    self.editboxKingdom = self:initEditBox(self.ui.m_editboxKingdom, 1)
    local function editCB(strEventName, pSender)
        if tostring(pSender) == "began" then
        elseif tostring(pSender) == "ended" then
            self:boxReturn()
        elseif tostring(pSender) == "return" then
            self:boxReturn()
        elseif tostring(pSender) == "changed" then
            self:editBoxTextChanged(self.editboxKingdom:getText())     
        end
    end
    self.editboxKingdom:registerScriptEditBoxHandler(editCB) 
    self.editboxName = self:initEditBox(self.ui.m_editboxName)
    local function editCBName(strEventName, pSender)
        if tostring(pSender) == "began" then
        elseif tostring(pSender) == "ended" then
            self:boxReturn()
        elseif tostring(pSender) == "return" then
            self:boxReturn()
        elseif tostring(pSender) == "changed" then
            self.editboxName:setText(self.editboxName:getText())    
        end
    end
    self.editboxName:registerScriptEditBoxHandler(editCBName) 
    self.contentEditBox = self:createMultiLineEditBox(self.ui.m_contentContainer)
    self.contentEditBox:call("setText", getLang('101383'))

    self.chooseItems = {} -- 选择的物品
    self.chooseCosts = {} -- 消耗
    self:updateChooseItems()
    self:updateChooseCosts()
    return true
end

function SkyCityTradeView:initEditBox(editNode, inputType)
    editNode:removeAllChildren()
	--输入框
	local editSize = editNode:getContentSize()
	local sprite9 = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
    local editBox = CCEditBox:create(editSize, nil)
    local inputLen = 20
    if inputType == 1 then -- 数字
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    elseif inputType == 2 then -- 邮箱
        inputLen = 40
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_EMAILADDR)
    else
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    end
	-- editBox:setText(getLang(""))
	editBox:setMaxLength(inputLen)
	editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	editBox:setFontColor(cc.c3b(255, 255, 255))
	editBox:setFontSize(18)
	editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
	editNode:addChild(editBox)

    return editBox
end

function SkyCityTradeView:editBoxTextChanged(text)
	self.m_serverEditBox:setFontColor(cc.c3b(34, 23, 7))
    local temp = ""
    for s in string.gmatch(text, "%d") do
        temp = temp .. s
    end
    self.m_serverEditBox:setText(temp)
end

function SkyCityTradeView:boxReturn(  )
	self:updateBtns()
end

function SkyCityTradeView:createMultiLineEditBox(node)
    local size = node:getContentSize()
    local editBox = InputFieldMultiLine:call("create", size, nil, 18)
    editBox:call("setAddH", 0)
    editBox:call("setMaxChars", 480)
    editBox:call("setLineNumber", 5)
    editBox:call("setFontColor", cc.c3b(255, 255, 255))	
    editBox:call("setSwallowsTouches", true)
    editBox:call("setMoveFlag", true)
    editBox:call("setcalCharLen", true)
    --editBox:call("setOnlySingleLine", true)
    -- editBox:call("setPlaceHolder", placeHolder)
    editBox:setPosition(ccp(0, 0))
    editBox:setAnchorPoint(ccp(0, 0))
    node:addChild(editBox)

    return editBox
end

function SkyCityTradeView:onEnter()
    registerScriptObserver(self, self.updatePlayer, "MsgTradeSearchPlayerCmd")
    registerScriptObserver(self, self.onTradeSendConfirmClose, "MsgradeSendConfirmClose")
    registerScriptObserver(self, self.tradeMailGiftSendBack, "MsgTradeMailGiftSendCmd")
    registerScriptObserver(self, self.updateChooseCosts, MSG_TOOL_CHANGE)
    gNotifierCenter:listen("SCTradeNumConfirm", self.updateChooseOne, self)
end

function SkyCityTradeView:onExit()
    unregisterScriptObserver(self, "MsgTradeSearchPlayerCmd")
    unregisterScriptObserver(self, "onTradeSendConfirmClose")
    unregisterScriptObserver(self, "MsgTradeMailGiftSendCmd")
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    gNotifierCenter:ignore("SCTradeNumConfirm", self.updateChooseOne, self)
end

function SkyCityTradeView:updateChooseOne(choosePosIdx, itemData, itemid, num)
    if itemData and num then
        itemData.showNumCount = num
    end
    self.chooseItems[choosePosIdx] = itemData

    self:updateChooseItems()
    self:updateChooseCosts()
end

function SkyCityTradeView:updatePlayer(dict)
    local item = dictToLuaTable(dict)

    local showPlayer = not string.isNilOrEmpty(item.uid)
    self.ui.m_playerDefault:setVisible(not showPlayer)
    self.ui.m_player:setVisible(showPlayer)
    self.curTransactionUid = item.uid or ""
    self:updateBtns()
    if not showPlayer then return end

    self.ui.m_headIcon:removeAllChildren()
    local pic = CCCommonUtilsForLua:call("getGeneralMiddleIcon", item.pic)
    local picSpr = CCLoadSprite:call("createSprite", pic)
    picSpr:setScale(0.8)
    self.ui.m_headIcon:addChild(picSpr)
    local nameStr = item.name or ""
    self.ui.m_nameTxt:setString(nameStr)
    self.ui.m_powerNode:setVisible(not string.isNilOrEmpty(item.power))
    if item.power then
        self.ui.m_powerValue:setString(CC_CMDITOAL(tonumber(item.power)))
    end
end

function SkyCityTradeView:updateChooseItems()
    local extraIds = {}
    for key, value in pairs(self.chooseItems) do
        if value.id then
            extraIds[value.id] = value.id
        end
        if value.configId then
            local eKey = string.format("%s_%d",value.configId,value.level)
            extraIds[eKey] = value.configId
        end
    end

	local cellClass = Drequire("game.SkyCity.Trade.SkyCityTradeItem")
	local tempCnt1 = 3 -- 默认个数
	local width = 600 / (tempCnt1+1)
	for k=1, tempCnt1 do
        local pos = ccp(-600*0.5-68 + width*k, -68)
        local v = self.chooseItems[k] or {}
        v.index = k
		local tagNum = 1000+k
        if not self.chooseItems[k] then
            v.scItemType = self.ctl.SCTradeItemType.None
        end
        v.showSelectBg = false
        v.clickCallback = function(itemData)
            if self.chooseItems[k] then
                local view = Drequire("game.SkyCity.Trade.SkyCityTradeNumConfirm"):create(self.chooseItems[k],k)
                PopupViewController:addPopupView(view)
            else
                local posIdx = k --#self.chooseItems + 1 
                local view = Drequire("game.SkyCity.Trade.SkyCityTradeChooseView"):create(posIdx, extraIds)
                PopupViewController:addPopupView(view)
            end
        end
        v.onClearCb = function(itemData)
            self:updateChooseOne(itemData.index, nil)
        end
        local showClear = self.chooseItems[k] and true or false
		local node = self.ui.m_nodeChooseItems:getChildByTag(tagNum)
		if not node then
			node = cellClass:create(v,showClear)
			node:setPosition(pos)
			node:setTag(tagNum)
			self.ui.m_nodeChooseItems:addChild(node)
		else
			node:updateData(v,showClear)
		end
	end
end

function SkyCityTradeView:updateChooseCosts()
    -- 处理消耗
    local tempCost = {}
    for k, value in pairs(self.chooseItems) do
        if value.consume then
            local costArr = string.split(value.consume,";")
            local costItemId = atoi(costArr[1])
			local itemNeedNum = atoi(costArr[2])
            local num = itemNeedNum * value.showNumCount
            tempCost[k] = {itemid=costItemId,costNum=num}
        end
    end
    self.chooseCosts = {}
    for key, value in pairs(tempCost) do
        local num = self.chooseCosts[value.itemid] or 0
        num = num + value.costNum
        self.chooseCosts[value.itemid] = num
    end
    if table.isNilOrEmpty(self.chooseCosts) then -- 没选默认
        self.chooseCosts[36013288] = 0
    end

    local index = 1
    for costItemId, itemNeedNum in pairs(self.chooseCosts) do
        if self.ui["m_costNode"..index] then
            self.ui["m_costNode"..index]:setVisible(true)
            local toolInfo = ToolController:call("getToolInfoForLua", costItemId)
            local count = toolInfo and toolInfo:call("getCNT") or 0
            local iconNode = self.ui["m_item"..index]
            local itemData = {type = 0,itemId = costItemId}
            LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 60, nil, nil, nil, true)
            iconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
            self:setCostlbNum(count,itemNeedNum,costItemId,self.ui["m_costlbNode"..index],"m_costLabel"..index,self.ui["m_btnItemGet"..index])
        end
        index = index + 1
    end

    self:updateBtns()
end

function SkyCityTradeView:updateBtns()
    local serverId = self.editboxKingdom:getText()
    local name = self.editboxName:getText()
    local contentStr = self.contentEditBox:call("getText")
    local canSearch = string.isNilOrEmpty(serverId)==false and string.isNilOrEmpty(name) == false
    self.ui.m_btnSearch:setEnabled(canSearch)

    if string.isNilOrEmpty(serverId) or string.isNilOrEmpty(name) or string.isNilOrEmpty(contentStr) or string.isNilOrEmpty(self.curTransactionUid) then
        self.ui.m_btnSend:setEnabled(false)
        return
    end
    if table.isNilOrEmpty(self.chooseItems) then
        self.ui.m_btnSend:setEnabled(false)
        return
    end
    local canSend = true
    for costItemId, itemNeedNum in pairs(self.chooseCosts) do
        local toolInfo = ToolController:call("getToolInfoForLua", costItemId)
        local count = toolInfo and toolInfo:call("getCNT") or 0
        if count < itemNeedNum then
            canSend = false
            break
        end
    end
    self.ui.m_btnSend:setEnabled(canSend) 
end

function SkyCityTradeView:onClickPaste()
    local key = CCDeviceForLua:call("clipboardGetText")
    self.editboxName:setText(key)
    self:updateBtns()
end

function SkyCityTradeView:onClickSearch()
    local serverId = self.editboxKingdom:getText()
    local name = self.editboxName:getText()
    self.ctl:reqSearchPlayer(name,tonumber(serverId))
end

function SkyCityTradeView:onClickSend()
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local _playerUid = _playerInfo:getProperty("uid")
    if self.curTransactionUid == _playerUid or string.isNilOrEmpty(self.curTransactionUid) then
        return
    end

    local serverId = self.editboxKingdom:getText()
    local name = self.editboxName:getText()
    local contentStr = self.contentEditBox:call("getText")
    local params = {
        transactionUid = self.curTransactionUid,
        serverId = tonumber(serverId),
        name = name,
        contents = contentStr,
        chooseItems = self.chooseItems,
        costItems = self.chooseCosts,
        transactionType = self.ctl.TransactionType.DECORATION,
    }
    local view = Drequire("game.SkyCity.Trade.SkyCityTradeSendConfirm"):create(params)
    PopupViewController:addPopupView(view)
end

function SkyCityTradeView:setCostlbNum(count, itemNeedNum, costItemId, lbCostNode, lbName, pGetNode)
    local text1 = CC_ITOA_2K(count)
    self.ui[lbName.."_0"]:setString(text1)
	self.ui[lbName.."_0"]:setColor(count>= itemNeedNum and cc.GREEN or cc.RED)
	local str = string.format("/%s",CC_CMDITOA(atoi(itemNeedNum)))
	self.ui[lbName.."_1"]:setString(str)
	local tempLb1 = cc.Label:createWithSystemFont(text1, "Helvetica", 18)
	local tempLb2 = cc.Label:createWithSystemFont(str, "Helvetica", 18)
    local width = tempLb1:getContentSize().width - tempLb2:getContentSize().width
	lbCostNode:setPositionX(width*0.5+13)
end

function SkyCityTradeView:onTradeSendConfirmClose()
    self.chooseItems = {} 
    self.chooseCosts = {}
    self:updateChooseItems()
    self:updateChooseCosts()
end

function SkyCityTradeView:tradeMailGiftSendBack(dict)
    local tbl = dictToLuaTable(dict)
    if tbl and not string.isNilOrEmpty(tbl.remainConsume) then
        local tempData = string.splitNSep(tbl.remainConsume, "|;" )
        for index, value in ipairs(tempData or {}) do
            local costItemId = tonumber(value[1])
            local count = atoi(value[2])
            local tinfo = ToolController:call("getToolInfoForLua", costItemId)
            if tinfo then
                tinfo:call("setCNT", count)
            end
        end
    end
    self:updateChooseCosts()
end

function SkyCityTradeView:onBtnItemGet(pSender, event)
	local tag = pSender:getTag()
    local costItemId = ""
    local idx = 1
    for id, itemNeedNum in pairs(self.chooseCosts) do
        if tag == idx then
            costItemId = id
            break
        end
        idx = idx + 1
    end
	if string.isNilOrEmpty(costItemId) then return end
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(costItemId)
    if view then
        PopupViewController:addPopupView(view)
    end
end


function SkyCityTradeView:onClickBtnBack()
    PopupViewController:call("removePopupView", self)
end

return SkyCityTradeView