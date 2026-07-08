local SkyCityTradeSendConfirm = class("SkyCityTradeSendConfirm",
	function()
		return PopupBaseView:create()
	end
)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function SkyCityTradeSendConfirm:create(params)
	local view = SkyCityTradeSendConfirm.new()
	utils.getExtendClass( "Template_ui" ):create(view,"SkyCityTradeSendConfirm.ccbi",0,nil,true,{"onClickSend","onCloseButtonClick"})
	if view:initView(params) then
		return view
	end
end

function SkyCityTradeSendConfirm:initView(params)
	self.params = params
	self.ctl = require("game.SkyCity.Trade.SkyCityTradeController").getInstance()

	self.ui.m_titleLabel:setString(getLang("52691710"))
	self.ui.m_lbTitle:setString(getLang("52691711"))
	self.ui.m_lbTitleCost:setString(getLang("139076"))
	self.ui.m_lbTip:setString(getLang("52691712"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSend, getLang("105302"))

	local str = getLang("52691713", params.serverId, params.name)
	self.ui.m_lbKingdom:setString(str)
	self:setChooseItems(params.chooseItems)
	self:setCostItems(params.costItems)

	registerTouchHandler(self)
	return true
end

function SkyCityTradeSendConfirm:setChooseItems(chooseItemData)
	table.sort(chooseItemData, function(a, b)
		if a.index and b.index then
			return a.index < b.index
		end
	end)
	local chooseItems = {}
	for key, value in pairs(chooseItemData) do
		table.insert(chooseItems, value)
	end

	local transactionGift = {}
    local cellClass = Drequire("game.SkyCity.Trade.SkyCityTradeItem")
	local tempCnt1 = #chooseItems
	local scaleNum = 0.8
	local width = 380 / (tempCnt1+1)
	self.ui.m_btnSend:setEnabled(tempCnt1>0)
	for k=1, tempCnt1 do
        local pos = ccp(-380*0.5-68*scaleNum + width*k, -68*scaleNum)
        local v = chooseItems[k]
        v.index = k
		local tagNum = 1000+k
        v.showSelectBg = false
		v.clickCallback = nil
		local node = self.ui.m_infoList1:getChildByTag(tagNum)
		if not node then
			node = cellClass:create(v)
			node:setScale(scaleNum)
			node:setPosition(pos)
			node:setTag(tagNum)
			self.ui.m_infoList1:addChild(node)
		else
			node:updateData(v)
		end

		local id = v.id or v.configId
		local showNumCount = v.showNumCount or 1
		if showNumCount > 0 then
			if v.scItemType == self.ctl.SCTradeItemType.Ornament then
				if CCCommonUtilsForLua:isFunOpenByKey("decoration_stack") then
					local vData = v.list and v.list[1] or nil
					if vData then
						local isBig =  utils.isAppVersionBigThan('9.24')
						if not isBig then 
							for index = 1, showNumCount do
								local uuidStr = vData.uuid or ""
								local str = string.format("%s;%d;%s", id, 1, uuidStr)
								table.insert(transactionGift, str)
							end
						else 
							-- 堆叠发
							local uuidStr = vData.uuid or ""
							local str = string.format("%s;%d;%s", id, showNumCount, uuidStr)
							table.insert(transactionGift, str)
						end
					end
				else
					for index = 1, showNumCount do
						local vData = v.list and v.list[index] or nil
						if vData then
							local uuidStr = vData.uuid or ""
							local str = string.format("%s;%d;%s", id,1,uuidStr)
							table.insert(transactionGift, str)
						end
					end
				end
			else
				local uuidStr = v.uuid or ""
				local str = string.format("%s;%d;%s", id,showNumCount,uuidStr)
				table.insert(transactionGift, str)
			end
		end
	end
	self.transactionGiftStr = table.concat(transactionGift, "|" )
end

function SkyCityTradeSendConfirm:setCostItems(costItems)
	local cellClass = Drequire("game.SkyCity.Trade.SkyCityTradeItem")
	local consumesArr = {}
	local temp = {}
	for key, value in pairs(costItems) do
		table.insert(temp, {id=key,num=value, showNumCount=value, scItemType = self.ctl.SCTradeItemType.Good })
		table.insert(consumesArr, key)
	end
	local tempCnt1 = #temp
	local scaleNum = 0.8
	local width = 380 / (tempCnt1+1)
	for k=1, tempCnt1 do
        local pos = ccp(-380*0.5-68*scaleNum + width*k, -68*scaleNum)
        local v = temp[k]
        v.index = k
		local tagNum = 2000+k
        v.showSelectBg = false
		local node = self.ui.m_infoList1:getChildByTag(tagNum)
		if not node then
			node = cellClass:create(v)
			node:setScale(scaleNum)
			node:setPosition(pos)
			node:setTag(tagNum)
			self.ui.m_infoList2:addChild(node)
		else
			node:updateData(v)
		end
	end

	self.consumeItems = table.concat(consumesArr, ";" )
end

function SkyCityTradeSendConfirm:onClickSend()
	local params = {
		transactionUid = self.params.transactionUid,
		transactionServer = self.params.serverId,
		contents = self.params.contents,
		consumeItem = self.consumeItems,
		transactionType = tonumber(self.params.transactionType),
		transactionGift = self.transactionGiftStr,
	}
	self.ui.m_btnSend:setEnabled(false)
	self.ctl:reqMailGiftSend(params)

	CCSafeNotificationCenter:postNotification("MsgradeSendConfirmClose")
	self:call("closeSelf")
end

function SkyCityTradeSendConfirm:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function SkyCityTradeSendConfirm:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function SkyCityTradeSendConfirm:onCloseButtonClick()
	self:call("closeSelf")
end

return SkyCityTradeSendConfirm