
---------------------------------------新版 MonthCard Start --------------------------------------------
local NewMonthCardCellSize = CCSize(640, 252)
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
local NewMonthCardCell = class("NewMonthCardCell", function()
    return CCTableViewCell:new()
end)

function NewMonthCardCell:create(param)
	dump(" NewMonthCardCell is ~~~~~~~ create ~~~")
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	ccbiURL = "ccbi/MonthCardBuyCell_new.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
	if nodeccb == nil then
		return false
	end
	self:setContentSize(NewMonthCardCellSize)
	self:addChild(nodeccb)
	registerNodeEventHandler(self)

	self:refresh(param)

	return self
end

function NewMonthCardCell:onEnter()
	dump("NewMonthCardCell:onEnter ~~~~~~~~~~~AAAAAAAAAAAAA")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function NewMonthCardCell:onExit()
	dump("NewMonthCardCell:onExit ~~~~~~~~~~~BBBBBBBBBBBBB")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function NewMonthCardCell:refresh(param)
	dump("NewMonthCardCell:refresh ~~~~~~~~~~~BBBBBBBBBBBBB")
	self.itemData = param.itemData   -- 月卡对应礼包数据

	local maxNum = #self.itemData.data
    local goldItemData = self.itemData.data[maxNum].goldItem
    local monthData = self.itemData.data[maxNum].monthData
	-- 名字
    self.m_lblTitle1:setString(getLang(goldItemData.name));

    local rewardStrList = string.split(goldItemData.gift_show, ";")
    local gift_show = rewardStrList[1]
    -- 先处理组合礼包数.options then
    	local selectIndex = LibaoCommonFunc.getGroupIndexById(monthData.mItemId)
    	if rewardStrList[selectIndex] then
    		gift_show = rewardStrList[selectIndex]
    	end

    -- 奖励物品icon
    local rewardStr = string.split(gift_show, "|")
    if #rewardStr > 1 then
    	if rewardStr[1] == "1" then
    		self.m_ItemIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "UI_Glod_Coin.png"))
    	else
    		local strIcon = CCCommonUtilsForLua:getPropById(rewardStr[1], "icon")
    		if string.find(strIcon, ".png") == nil then
    			strIcon = strIcon..".png"
    		end

    		self.m_ItemIcon:setDisplayFrame(CCLoadSprite:call("loadResource", strIcon))
    	end
    	self.m_goldLabel:setString(rewardStr[2])
    else
    	self.m_ItemIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "UI_Glod_Coin.png"))
    	self.m_goldLabel:setString("")
    	dump(self.itemData, " NewMonthCardCell no gift_show ", 10)
    end

    self.m_desTxt:setString(getLang(goldItemData.m_slogan))

    dump("self.itemData canReward is: "..tostring(self.itemData.canReward))
	if self.itemData.canReward then
		-- 可领奖
		-- 剩余天数
		self.m_sprRemainNode:setVisible(true)
        local title = getLang("101024")..":"..(monthData.mCount - monthData.mTimes)
        self.m_lblTitleRemain:setString(title)

        -- 显示为领奖或倒计时
        self:update()
	else
		-- 不可领奖,需购买
		-- 剩余天数隐藏
		self.m_sprRemainNode:setVisible(false)
		if #self.itemData.data == 1 then
			local label = LuaController:call("getDollarString", goldItemData.dollar, goldItemData.product_id)
			self.dollarTxt = getLang("101245", label)
			self.m_lblTime:setString(self.dollarTxt)
		else
			self.m_lblTime:setString(getLang("108591"))
		end
		self.timeSign:setVisible(false)
		self.m_btnReward:setEnabled(true)
	end

    -- 背景图
    local pngName = "newMonthCardBg_"..goldItemData.popup_image..".png"
    local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pngName)
    if not ret then
    	pngName = "newMonthCardBg_"..goldItemData.id..".png"
    	ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pngName)
    end

    if (ret) then
        self.m_monthCardBg:setSpriteFrame(CCLoadSprite:call("loadResource", pngName))
    else
        self.m_monthCardBg:setSpriteFrame(CCLoadSprite:call("loadResource", "yue_ka.png"))
    end
end

function NewMonthCardCell:onTouchBegan(x, y)
end
function NewMonthCardCell:onTouchMoved(x, y)
	
end
function NewMonthCardCell:onTouchEnded(x, y)
end

function NewMonthCardCell:update()
	if self.itemData.canReward then
		self.m_btnReward:setEnabled(true)
		if self.itemData.mAccepted then
            -- 已领奖
			local curTime = getTimeStamp()
			local tomorrowTime = MonthCardController.getInstance():getTomorrowTime()
			if curTime < tomorrowTime then
				local needTime = tomorrowTime - curTime
				self.m_lblTime:setString(format_time(needTime))
				self.timeSign:setVisible(true)
				self.m_btnReward:setEnabled(false)
			else
				MonthCardController.getInstance():resetAllMonthCardLIst()
				self.m_lblTime:setString(getLang("107516"))
				self.timeSign:setVisible(false)
			end
		else
			self.m_lblTime:setString(getLang("107516"))
			self.timeSign:setVisible(false)
        end
	end
end

function NewMonthCardCell:onClickReward()
	local monthData = self.itemData.data[1].monthData
	if self.itemData.canReward then
		-- 可领奖
		if monthData.mAccepted then
			-- 已领奖
		else
			self.m_btnReward:setEnabled(false)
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

function NewMonthCardCell:touchFunc()
	self:showRewardInfo()
end

function NewMonthCardCell:showRewardInfo()
	local path = "game.LiBao.MonthCard.MonthCardShowView"
    local groupMoreView = Drequire(path):create(self.itemData)
    PopupViewController:addPopupView(groupMoreView)
end
------------------------------------------新版 MonthCardCell End --------------------------------------------


return NewMonthCardCell