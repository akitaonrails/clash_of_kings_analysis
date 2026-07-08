local kpiCenterIntegrateMonthCardCell = class("kpiCenterIntegrateMonthCardCell",
    function()
        return cc.Layer:create()
    end
)
kpiCenterIntegrateMonthCardCell.__index = kpiCenterIntegrateMonthCardCell
function kpiCenterIntegrateMonthCardCell:create(idx)
    local ret = kpiCenterIntegrateMonthCardCell.new()
    Drequire("game.kpiCenter.monthCard.kpiCenterIntegrateMonthCardCell_ui"):create(ret)
	ret:initView()
    return ret
end

function kpiCenterIntegrateMonthCardCell:refreshCell(info , idx)
    self:refresh(info)
end


function kpiCenterIntegrateMonthCardCell:initView()
	self.payButton1 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})
    self.payButton2 =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_lblTime ,hideNodeName = "m_lblTime",parent = self.ui})
end

local NewMonthCardCellSize = CCSize(640, 252)
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")

function kpiCenterIntegrateMonthCardCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function kpiCenterIntegrateMonthCardCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function kpiCenterIntegrateMonthCardCell:refresh(param)
	-- dump(param, "kpiCenterIntegrateMonthCardCell:refresh ~~~~~~~~~~~",10)
	self.itemData = param  -- 月卡对应礼包数据
	local maxNum = #self.itemData.data
    local goldItemData = self.itemData.data[maxNum].goldItem
    local monthData = self.itemData.data[maxNum].monthData
    self.xuFeiCardDays = monthData.conCount 
	self.curLeftDays = 0
	self.curMonthData = monthData

	-- 名字
    self.ui.m_lblTitle1:setString(getLang(goldItemData.name));

    local rewardStrList = string.split(goldItemData.gift_show, ";")
    local gift_show = rewardStrList[1]
    -- 先处理组合礼包数.options then
    	local selectIndex = LibaoCommonFunc.getGroupIndexById(monthData.mItemId)
    	if rewardStrList[selectIndex] then
    		gift_show = rewardStrList[selectIndex]
    	end

    -- 奖励物品icon
    self.ui.m_nodeQJS:setVisible(false) --奇迹石奖励
    self.ui.m_nodeRwds:setVisible(true) --通用奖励
	local rewardStr = string.split(gift_show, "|")
	local tempIcon = ""
	local tempNum = ""
    if #rewardStr > 1 then
		if rewardStr[1] == "1" then
			tempIcon = "UI_Glod_Coin"
    		self.ui.m_ItemIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "UI_Glod_Coin.png"))
    	else
    		local strIcon = CCCommonUtilsForLua:getPropById(rewardStr[1], "icon")
			tempIcon = strIcon
			if string.find(strIcon, ".png") == nil then
    			strIcon = strIcon..".png"
    		end
			
    		self.ui.m_ItemIcon:setDisplayFrame(CCLoadSprite:call("loadResource", strIcon))
    	end
    	local rwdTxt = rewardStr[2]
    	if monthData.mItemId and monthData.mItemId == SPECIAL_MONTH_CARD_ID_QJS then 
    		self.ui.m_nodeRwds:setVisible(false)
    		self.ui.m_nodeQJS:setVisible(true)
			self.ui.m_goldLabel2:setString("x2")
			tempNum = "x2"
    		-- self.ui.m_goldLabel2:setString(getLang(rwdTxt))
			local strIcon = CCCommonUtilsForLua:getPropById(rewardStr[1], "icon")
			tempIcon = strIcon
			strIcon = strIcon ..".png"
    		self.ui.m_ItemIcon2:setDisplayFrame(CCLoadSprite:call("loadResource", strIcon))
		else
			tempNum = rwdTxt
    		self.ui.m_goldLabel:setString(rwdTxt)
    	end
    else
    	self.ui.m_ItemIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "UI_Glod_Coin.png"))
    	self.ui.m_goldLabel:setString("")
    	-- dump(self.itemData, " kpiCenterIntegrateMonthCardCell no gift_show ", 10)
    end

	if CCCommonUtilsForLua:isFunOpenByKey("monthlypack_level") then
		self.ui.m_nodeQJS:setVisible(false)
		self.ui.m_nodeRwds:setVisible(false)
		self.ui.m_nodeNewRwds:setVisible(true)

		local rwdData = {}
		if #monthData.coin > 0 then
			local itemId = monthData.coin[1].id
			local num = atoi(monthData.coin[1].num)
			local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", itemId, "icon")
			table.insert(rwdData, { 
				["icon"] = icon, 
				["num"] = tostring(num),
			})
		end

		if monthData.exp > 0 then
			table.insert(rwdData, { 
				["icon"] = "month_exp", 
				["num"] = tostring(monthData.exp * atoi(monthData.mCount)),
			})
		end

		if monthData.power > 0 then
			table.insert(rwdData, { 
				["icon"] = "month_power", 
				["num"] = tostring(monthData.power),
			})
		end

		if tempIcon ~= "" and tempNum ~= "" then
			table.insert(rwdData, { 
				["icon"] = tempIcon, 
				["num"] = tempNum,
			})
		end

		local width = 8
		
		self.ui.m_nodeNew:removeAllChildren()
		-- dump(rwdData, "rwdData")
		for _, data in ipairs(rwdData) do
			local numLabel = cc.Label:createWithSystemFont(data.num , "Helvetica", 18, cc.size(0.0,0))
			numLabel:setColor(cc.c3b(255, 228, 0))
			numLabel:setAnchorPoint(ccp(1, 0.5))
			numLabel:setPosition(-width, 0)
			self.ui.m_nodeNew:addChild(numLabel)

			local twidth = numLabel:getContentSize().width
			width = width + twidth

			local icon = CCLoadSprite:createSprite(data.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_GOODS)
			CCCommonUtilsForLua:setSpriteMaxSize(icon, 40, true)
			icon:setAnchorPoint(ccp(1, 0.5))
			icon:setPosition(-width, 0)
			self.ui.m_nodeNew:addChild(icon)
			width = width + 50
		end
		-- self.ui.m_newRwdBg:setContentSize(cc.size(width, 40))
	end

    self.ui.m_desTxt:setString(getLang(goldItemData.m_slogan))

	if self.itemData.canReward then
		-- 可领奖
		-- 剩余天数
		self.ui.m_sprRemainNode:setVisible(true)
        local title = getLang("101024")..":"..(monthData.mCount - monthData.mTimes)
        self.curLeftDays = monthData.mCount - monthData.mTimes
        self.ui.m_lblTitleRemain:setString(title)

        -- 显示为领奖或倒计时
        self:update()
	else
		-- 不可领奖,需购买
		-- 剩余天数隐藏
		self.ui.m_sprRemainNode:setVisible(false)
		if #self.itemData.data == 1 then
			local label = LuaController:call("getDollarString", goldItemData.dollar, goldItemData.product_id)
			self.dollarTxt = getLang("101245", label)
			self.ui.m_lblTime:setString(self.dollarTxt)

			if  self.payButton2 then 
				self.payButton2:setString(math.ceil(tonumber(goldItemData.dollar or 0)))
			end 
		else
			self.ui.m_lblTime:setString(getLang("108591"))
			if self.payButton2 then 
				self.payButton2:setString(getLang("108591"),false)
			end 
		end
		self.ui.timeSign:setVisible(false)
		self.ui.m_btnReward:setEnabled(true)
	end

    -- 背景图
    local pngName = "newMonthCardBg_"..goldItemData.popup_image..".png"
    local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pngName)
    if not ret then
    	pngName = "newMonthCardBg_"..goldItemData.id..".png"
    	ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pngName)
    end

    if (ret) then
        self.ui.m_monthCardBg:setSpriteFrame(CCLoadSprite:call("loadResource", pngName))
    else
        self.ui.m_monthCardBg:setSpriteFrame(CCLoadSprite:call("loadResource", "yue_ka.png"))
    end

    local frame = CCLoadSprite:call("getSF", "huxiguangxiao.png")
    if frame ~= nil then 
        self.ui.sprXufei:setSpriteFrame(frame)
        self.ui.sprXufei:setPreferredSize(cc.size(635, 263))
    end
    self:updateXuFeiInfo()

    --科技二队列 特效
	self.ui.m_rectPic:setVisible(false)
	self.ui.m_guideHand:setVisible(false)
    -- dump(goldItemData, "goldItemDatagoldItemData")
	if nil ~= MonthCardController.getInstance():getOffset() and 
		goldItemData.id == MonthCardController.getInstance():getOrientationCard() then
		self.ui.m_rectPic:setVisible(true)
		self.ui.m_guideHand:setVisible(true)

        local fadeIn = cc.FadeIn:create(1)
        local fadeOut = cc.FadeOut:create(1)
        local actionRepeat = cc.RepeatForever:create(cc.Sequence:create(fadeIn,fadeOut))
		self.ui.m_rectPic:stopAllActions()
		self.ui.m_rectPic:runAction(actionRepeat)
		
		local fadeIn = cc.FadeIn:create(0.6)
        local fadeOut = cc.FadeOut:create(0.6)
		local actionRepeat = cc.Repeat:create(cc.Sequence:create(fadeIn,fadeOut), 3)
		self.ui.m_guideHand:stopAllActions()
		self.ui.m_guideHand:runAction(actionRepeat)
	end
	
	--自动打怪入口
	local ctrl = require("game.autoQueue.AutoQueueController").getInstance()
	if ctrl:isWeekCard(monthData.mItemId) and ctrl:getWeekCardLeftDay() > 0 then
		self.ui.m_autoNode:setVisible(true)
	else
		self.ui.m_autoNode:setVisible(false)
	end
end

function kpiCenterIntegrateMonthCardCell:update()
	if self.itemData.canReward then
		self.ui.m_btnReward:setEnabled(true)
		if self.itemData.mAccepted then
            -- 已领奖
			local curTime = getTimeStamp()
			local tomorrowTime = MonthCardController.getInstance():getTomorrowTime()
			if curTime < tomorrowTime then
				local needTime = tomorrowTime - curTime
				self.ui.m_lblTime:setString(format_time(needTime))
				self.ui.timeSign:setVisible(true)
				self.ui.m_btnReward:setEnabled(false)
				if self.payButton2 then 
					self.payButton2:setString(format_time(needTime),false)
				end 
			else
				MonthCardController.getInstance():resetAllMonthCardLIst()
				self.ui.m_lblTime:setString(getLang("107516"))
				if self.payButton2 then 
					self.payButton2:setString(getLang("107516"),false)
				end 
				self.ui.timeSign:setVisible(false)
			end
		else
			self.ui.m_lblTime:setString(getLang("107516"))
			if self.payButton2 then 
				self.payButton2:setString(getLang("107516"),false)
			end 
			self.ui.timeSign:setVisible(false)
        end
	end
end

function kpiCenterIntegrateMonthCardCell:getMonthCardDays(xufeiCardId)
	for k,v in pairs(self.itemData.data) do
		if v and v.goldItem and v.goldItem.id == xufeiCardId then
			return tonumber(v.goldItem.count)
		end
	end
	return -1
end

function kpiCenterIntegrateMonthCardCell:updateXuFeiInfo()
	local function showXuFei(bShow)
		self.ui.sprXufei:setVisible(bShow)
		self.ui.m_btnXueFei:setVisible(bShow)
	end 
	if not self.itemData or not self.itemData.data  or self.curLeftDays == 0 then
		showXuFei(false)
		return
	end
	local funOpen = CCCommonUtilsForLua:isFunOpenByKey("month_card_notic")
	if not funOpen then
		showXuFei(false)
		return
	end
	local monthData = self.itemData.data[#self.itemData.data].monthData
	local function showXuFeiData()
		-- 王者归来专属月卡续费需要和归来标致统一
		if monthData.beKingReturnCard and ToNewServerController.getInstance():getStatus() ~= 1 then
			showXuFei(false)
			return	
		end
		showXuFei(true)
		local btnTxt = ""
		local dataSize = #self.itemData.data
		if self.itemData.orgData then
			dataSize = #self.itemData.orgData
		end
		if dataSize > 1 or monthData.options then
			btnTxt = getLang("9200664") --9200664=续费
			self.ui.m_pLabelPrice:setString(btnTxt)

			if self.payButton1 then 
				self.payButton1:setString(btnTxt,false)
			end 
		else
			 local goldItemData = self.itemData.data[1].goldItem
			local label = LuaController:call("getDollarString", goldItemData.dollar, goldItemData.product_id)
			btnTxt = getLang("9200664")..label
			self.ui.m_pLabelPrice:setString(btnTxt)

			if self.payButton1 then 
				self.payButton1:setString(math.ceil(tonumber(goldItemData.dollar or 0)))
			end 
		end
		--CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnXueFei, btnTxt)
		if nil == MonthCardController.getInstance():getOffset() then
			local delay = cc.DelayTime:create(0.3)
			local fadeIn = cc.FadeIn:create(0.8)
			local fadeOut = cc.FadeOut:create(0.5)
			local seq = cc.Sequence:create(fadeIn, delay, fadeOut)
			local forever = cc.RepeatForever:create(seq)
			self.ui.sprXufei:stopAllActions()
			self.ui.sprXufei:runAction(forever)
		else
			self.ui.sprXufei:setVisible(false)
			if self.payButton1 then 
				self.payButton1:setVisible(true)
			end 
		end
	end
	local continuePayOn = CCCommonUtilsForLua:isFunOpenByKey("month_card_continuePay")
	if continuePayOn then
		showXuFeiData()
		return
	end
	if self.xuFeiCardDays > 0 then 
		showXuFei(false)
        local title = getLang("101024")..":"..(monthData.mCount - monthData.mTimes)
        self.curLeftDays = monthData.mCount - monthData.mTimes
        self.ui.m_lblTitleRemain:setString(title)

	else
		local noticeDays = MonthCardController.getInstance():getNoticeDays()
		if self.curLeftDays > 0 
		    and (self.curLeftDays < noticeDays 
				   or (self.curLeftDays == noticeDays and self.itemData.canReward and self.itemData.mAccepted == false)
			)
		    then
			showXuFeiData()
	    else
			showXuFei(false)
	   	end
	end
end

--续费
function kpiCenterIntegrateMonthCardCell:onClickXuFei()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local monthData = self.itemData.data[1].monthData
	local dataSize = #self.itemData.data
	if self.itemData.orgData then
		dataSize = #self.itemData.orgData
	end
	if dataSize > 1 or monthData.options then
		local continuePayOn = CCCommonUtilsForLua:isFunOpenByKey("month_card_continuePay")
		if continuePayOn then
			-- dump(monthData.mItemId, "monthData.mItemId is:")
			LiBaoController.getInstance():callPayment(monthData.mItemId, 6)
		else
			local path = "game.LiBao.MonthCard.MonthCardShowView"
			local tblNewData = clone(self.itemData)
			tblNewData.data = tblNewData.orgData or tblNewData.data
			tblNewData.canReward = false
			for k, v in pairs(tblNewData.data) do
				if v and v.monthData then
					v.monthData.mBuy = false
				end
			end
			local groupMoreView = Drequire(path):create(tblNewData, true)
			PopupViewController:addPopupView(groupMoreView)
		end
	else
		LiBaoController.getInstance():callPayment(monthData.mItemId, 6)
	end
end

function kpiCenterIntegrateMonthCardCell:gotoSpecialMonthCard()
	local view = Drequire("game.WelfareIntegrate.monthCard.MonthCardSpecialView"):create(self.itemData)
	PopupViewController:addPopupView(view)
end

function kpiCenterIntegrateMonthCardCell:onClickReward()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if self:isUnlock() == false then
		return
	end
	local monthData = self.itemData.data[1].monthData
	if monthData and monthData.mItemId == SPECIAL_MONTH_CARD_ID_QJS then --进入特权月卡界面
		-- dump("76300 buy clicked+++")
		self:gotoSpecialMonthCard()
		return  
	end

	if self.itemData.canReward then
		-- 可领奖
		if monthData.mAccepted then
			-- 已领奖
		else
			self.ui.m_btnReward:setEnabled(false)
			MonthCardController.getInstance():getMonthcardReward(monthData.mItemId)
		end
	else
		if #self.itemData.data > 1 or monthData.options then
			-- 进入
			self:showRewardInfo()
		else
			LiBaoController.getInstance():callPayment(monthData.mItemId, 6)
		end
	end
end

function kpiCenterIntegrateMonthCardCell:showRewardInfo()
	-- dump(self.itemData, "kpiCenterIntegrateMonthCardCell:showRewardInfo+++",10)
	if self:isUnlock() == false then
		return
	end
	if self.itemData.data and self.itemData.data[1] and self.itemData.data[1].monthData 
			and  self.itemData.data[1].monthData.mItemId == SPECIAL_MONTH_CARD_ID_QJS then --进入特权月卡界面
		-- dump("76300 cell touchend+++")
		self:gotoSpecialMonthCard()
		return  
	end

	local path = "game.LiBao.MonthCard.MonthCardShowView"
    local groupMoreView = Drequire(path):create(self.itemData)
    PopupViewController:addPopupView(groupMoreView)
end

function kpiCenterIntegrateMonthCardCell:onClickAuto()
	local setView = Drequire("game.autoQueue.AutoQueueMainView"):create(1)
    PopupViewController:addPopupView(setView)
end

function kpiCenterIntegrateMonthCardCell:isUnlock()
	return FunOpenController:isUnlock(string.format("card_%s", self.curMonthData.mItemId), true)
end

return kpiCenterIntegrateMonthCardCell