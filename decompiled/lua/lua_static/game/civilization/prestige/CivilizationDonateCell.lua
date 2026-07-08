-------------------------------------------- CivilizationDonateCell Start --------------------------------------------
local CivilizationDonateCell = class("CivilizationDonateCell", function()
    return cc.Layer:create()
end)

function CivilizationDonateCell:create(idx)
    local ret = CivilizationDonateCell.new()
    Drequire("game.civilization.prestige.CivilizationDonateCell_ui"):create(ret)
    return ret
end

function CivilizationDonateCell:refreshCell(info , idx)
	self.m_info = info
	if info.itemid and info.reputation_point then --and info.donateLimit and info.nowDonate then
		self.m_itemId = tonumber(info.itemid)
		self.m_donateLimit = tonumber(CivilizationController:getDonateLimit())
		self.m_singleDonatePoint = tonumber(info.reputation_point)

		-- local getEffect =  CCCommonUtilsForLua:call("getEffectValueByNum", 2285)
		-- self.m_singleDonatePoint = self.m_singleDonatePoint * (1+ getEffect/100)

		self.m_nowDonate = tonumber(CivilizationController:getNowDonate())

		local name = CCCommonUtilsForLua:call("getNameById", tostring(self.m_itemId))
		self.ui.m_nameLabel:setString(name)
		local desc = CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "description")
		self.ui.m_desLabel:setString(getLang(desc))
		local icon = CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId))
		self.ui.m_picNode:removeAllChildren()
		local spr = CCCommonUtilsForLua:call("createGoodsIcon", self.m_itemId, self.ui.m_picNode, CCSize(90, 90))

		local toolInfo = ToolController:call("getToolInfoForLua", self.m_itemId)
		local count = 0
		if toolInfo == nil then
			MyPrint("HeroUseItemView getToolInfo fail with itemId "..tostring(self.m_itemId))
		else
			count = toolInfo:call("getCNT")
		end
		
		self.m_count = count

		self.ui.m_numLabel:setString(tostring(CC_CMDITOA(count)))
		self.m_canDonate = math.floor(self.m_donateLimit - self.m_nowDonate)  --可以捐献的空间
		if CCCommonUtilsForLua:isFunOpenByKey("reputation_donate_adder_open") == true then

			self.m_useMaxNum = self:newFunCheckCanUse()
			local needNum = math.ceil(self.m_canDonate / self.m_singleDonatePoint)
			self.m_needNum = needNum

		else
			local needNum = math.ceil(self.m_canDonate / self.m_singleDonatePoint)
			self.m_needNum = needNum
			self.m_useMaxNum = math.min(count, needNum)
		end

		if CivilizationController:isSpeicalDonateItem(self.m_itemId) then
			local curScore = CivilizationController:getCivilizationPrestige()
			local maxData = CivilizationController:getReputationMaxData()
			local leftScore = math.max(0, maxData.max_point - curScore)
			local needNum = math.ceil(leftScore/self.m_singleDonatePoint) 
			self.m_useMaxNum = math.min(count, needNum)
			self.m_canDonate = 0
		end

		
		-- if count < needNum  then
		-- 	self.m_needNum = count
		-- end
		if count > 0 then
			self.ui.m_buyNode:setVisible(false)	
			self.ui.m_useBtn:setVisible(true)
			self.ui.m_moreBtn:setVisible(false)
			CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_useBtn, getLang("102137"))
		else
			local shopData = nil
			if info.shop_id ~= "" and info.shop_id ~= "0" then
				shopData = ToolController:getShopItemData(info.shop_id)
			end

			if shopData then
				-- 有商店数据，
				local canBuyNum = shopData:getBuyCount()
				local hasBuyNum = shopData.m_todayBuy
				self.ui.m_numLabel:setString(CC_CMDITOA(hasBuyNum).."/"..CC_CMDITOA(shopData.m_buy_times_daily))
				self.ui.m_buyNode:setVisible(true)	
				self.ui.m_useBtn:setVisible(false)
				self.ui.m_moreBtn:setVisible(false)
				self.ui.m_btnMsgLabel:setString(getLang("5530047"))
				self.ui.m_inBtnGoldNum:setString(shopData.m_value1)
				self.m_shopData = shopData
				self.m_buyMaxNum = canBuyNum
				-- dump(self.m_buyMaxNum, "self.m_buyMaxNum is: ")
				if self.m_buyMaxNum > 0 then
					self.ui.m_buyBtn:setEnabled(true)
				else
					self.ui.m_buyBtn:setEnabled(false)
				end
			else
				-- 无商店数据，显示获取更多
				self.ui.m_numLabel:setString("0")
				self.ui.m_buyNode:setVisible(false)	
				self.ui.m_useBtn:setVisible(false)
				self.ui.m_moreBtn:setVisible(true)
				CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_moreBtn, getLang("102153"))
			end
		end
	end
end


function CivilizationDonateCell:newFunCheckCanUse()  --返回开启声望捐献等级加成新功能下，可以使用的声望之书数量

	local xmlData = CivilizationController:getReputationDanateOnXMLData() --xmlData表数据
	local playerNowExp = CivilizationController:showPlayerDonateExp() --玩家目前的经验值
	local levelUpNeedExp = CivilizationController:getNextLevelNeedExp() - playerNowExp --下一级需要的经验
	local donateMaxLv = CivilizationController:getPlayerDonateMaxLv() --获取最大级
	local playerNowAddition = CivilizationController:getPlayerNowAddition() * 0.01 --玩家目前的等级对应加成
	local playerNowLevel = CivilizationController:showPlayerDonateLevel() --玩家目前的等级

	local rate = 1 
	--local rate = CivilizationController:getDonateBookToExp() --声望之书转化经验等级的比率,目前为1:1


	local canDonateValue = self.m_canDonate  --今日可以捐献的声望空间

	local count = self.m_count  --背包中该道具的总数量
  
	local totalAddExp = self.m_singleDonatePoint * count * rate  --背包全部道具使用后加的经验值  

	local canUseNum = 0
	local tempExp = 0  --捐献的经验
	local  temPopularity = 0 --临时声望值
	local effectNum = CCCommonUtilsForLua:call("getEffectValueByNum", 2292)/100 --声望作用号，注意不是经验，经验还是按原来的走

	if levelUpNeedExp > totalAddExp or playerNowLevel >= donateMaxLv then --如果总共道具都达不到升级
        --这里去到加成之后的直 计算上限
		canUseNum = math.floor(canDonateValue / (self.m_singleDonatePoint * (effectNum+1)+ self.m_singleDonatePoint * playerNowAddition))
		canUseNum = math.min(canUseNum,count)
		return canUseNum
	else
		while canUseNum < count and temPopularity < canDonateValue do

			if self.m_singleDonatePoint*rate < levelUpNeedExp then --这本书没有导致升级

				--local additionExp = self.m_singleDonatePoint * (1+playerNowAddition) * effectNum
				local additionExp = self.m_singleDonatePoint * (1+effectNum)  + self.m_singleDonatePoint * playerNowAddition 
				levelUpNeedExp = levelUpNeedExp - self.m_singleDonatePoint * rate
				temPopularity = temPopularity + additionExp
				if temPopularity > canDonateValue then
					break
				else
					canUseNum = canUseNum + 1
				end
			else   --这本书导致它升级了
				--经验没有作用号，这里就不加了
			   --取得剩余经验 + 声望等级加成 
				tempExp = tempExp + math.floor(levelUpNeedExp * (1+playerNowAddition))

				if playerNowLevel < donateMaxLv then  --控制不能溢出最高级
					playerNowLevel = playerNowLevel + 1  --升到下一级
					playerNowAddition = tonumber(xmlData[playerNowLevel+1].Addition) * 0.01
				end			
				local leaveExp = self.m_singleDonatePoint - levelUpNeedExp
				tempExp = tempExp + math.floor(leaveExp *(1+playerNowAddition))

				local additionExp = self.m_singleDonatePoint * (1+effectNum)  + self.m_singleDonatePoint * playerNowAddition 
				temPopularity =  temPopularity + additionExp
				if playerNowLevel >= donateMaxLv then
					levelUpNeedExp = 2^40
				else
					levelUpNeedExp = tonumber(xmlData[playerNowLevel+2].exp) - leaveExp
				end

				if temPopularity < canDonateValue then
					canUseNum = canUseNum + 1
				else
					break
				end
			end
			
		end
		canUseNum = math.min(canUseNum,count)
		playerNowAddition = CivilizationController:getPlayerNowAddition() * 0.01
		return canUseNum
		
	end


end

function CivilizationDonateCell:onClickUseBtn()
	-- dump(" onClickUseBtn ~~~~~~")
	local toolInfo = ToolController:call("getToolInfoForLua", self.m_itemId)
	if toolInfo == nil or toolInfo:call("getCNT") <= 0 then
		-- require("game.CommonPopup.ItemGetMethodView")
		-- PopupViewController:call("addPopupView", ItemGetMethodView:create(self.m_itemId))
		return
	else
		if self:checkCanUse() == false then
			return
		end
		-- itemId, maxNum, target, useType, useTitle, useButtonName, showChanges, messagePosted ,singlePoint
	    local ToolNumSelectView = Drequire("game.CommonPopup.ToolNumSelectView")
	
	    local view = ToolNumSelectView:create(self.m_itemId, self.m_useMaxNum, nil, 3 , "190401" , "190369" , self.m_canDonate , "civilization_donate_message" ,self.m_singleDonatePoint)
	    PopupViewController:addPopupView(view)
	end
end

function CivilizationDonateCell:onClickMoreBtn()
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	PopupViewController:call("addPopupView", ItemGetMethodView:create(self.m_itemId))
end


function CivilizationDonateCell:onEnter()
end

function CivilizationDonateCell:onExit()
end

function CivilizationDonateCell:onClickBuyBtn()
	-- dump(" onGetClick ~~~~~~")
	if self:checkCanUse() == false then
		return
	end

    local function onYes(pObj) self:onYes1(pObj) end
    local handler = self:registerHandler(onYes) 

	local name = CCCommonUtilsForLua:call("getNameById", tostring(self.m_itemId))
	local des = CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "description")

    local dialog = StoreBuyConfirmDialog:call("showForLua2", 
        CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId)),
        name,
        getLang(des),
        tonumber(self.m_shopData.m_value1),
        -1,
        handler,
        self.ui.m_picNode:convertToWorldSpace(cc.p(0,0)),
        tonumber(WorldResourceType.Gold))

    if (dialog) then
        local maxNum = math.floor(GlobalDataCtr.getPlayerGold() / self.m_shopData.m_value1)
        maxNum = math.min(self.m_buyMaxNum, maxNum)
        maxNum = math.min(maxNum, self.m_needNum)
        dialog:call("showSliderBar", maxNum)
        self.showDialog = dialog
    end
end


function CivilizationDonateCell:onYes1(pObj)
	-- dump("CivilizationDonateCell:onYes1() ~~~~~~")
    local num = 1
    if (pObj) then
        local cInt = tolua.cast(pObj, "CCInteger")
        if (cInt) then
            num = cInt:getValue()
        end
    end
    self.m_itemBuyCount = num
    local price = self.m_shopData.m_value1 * num

    CCSafeNotificationCenter:call("postNotification", MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN)
    self.showDialog:call("closeSelf")
	local function callback() self:onUseTool1() end
	local callfunc = cc.CallFunc:create(callback)
    ToolController:call("shopBuyTool",tostring(self.m_shopData.m_id),num, price, callfunc)

end

function CivilizationDonateCell:onUseTool1()
	-- dump("CivilizationDonateCell:onUseTool1() ~~~~~~")
	self:refreshCell(self.m_info, 2)
    CCSafeNotificationCenter:call("postNotification", MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN)
	-- local ret = ToolController:call("useTool", self.m_itemId, self.m_itemBuyCount, true)
	local goodUuid = nil
	local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemId))
	if toolInfo == nil then
		MyPrint("CivilizationDonateCell:onUseTool1() ToolNumSelectView getToolInfo fail with itemId "..tostring(self.m_itemId))
		return
	else
		goodUuid = toolInfo:getProperty("uuid")
	end

	local pobj = CCDictionary:create()
	pobj:setObject(CCInteger:create(self.m_itemBuyCount), "count")
	pobj:setObject(CCString:create(goodUuid), "itemUUid")
	CCSafeNotificationCenter:postNotification("civilization_donate_message",pobj)
end

function CivilizationDonateCell:checkCanUse()
	local result = true
	if CivilizationController:getIsTopLevel(CivilizationController:getCivilizationPrestige()) then
		LuaController:flyHint("", "", getLang("5530260"))
		result = false
	end 
	if self.m_needNum <= 0 then
		LuaController:flyHint("", "", getLang("5530048"))
		result = false
	end
	return result
end






-------------------------------------------- CivilizationDonateCell End --------------------------------------------

return CivilizationDonateCell