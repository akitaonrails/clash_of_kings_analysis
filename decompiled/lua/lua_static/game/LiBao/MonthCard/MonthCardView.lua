local MonthCardView = class("MonthCardView",
    function()
        return PopupBaseView:create()
    end
)
MonthCardView.__index = MonthCardView
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
local NewMonthCardCellSize = CCSize(640, 252)
---------------------------------------MonthCard Start --------------------------------------------
local MonthCardCellSize = CCSize(640, 252)
local MonthCardCell = class("MonthCardCell", function()
    return CCTableViewCell:new()
end)

function MonthCardCell:create(param)
	dump(" MonthCardCell is ~~~~~~~ create ~~~")
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	ccbiURL = "ccbi/MonthCardBuyCell_new.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
	if nodeccb == nil then
		return false
	end
	self:setContentSize(MonthCardCellSize)
	self:addChild(nodeccb)
	registerNodeEventHandler(self)

	self:refresh(param)

	return self
end

function MonthCardCell:onEnter()
	dump("MonthCardCell:onEnter ~~~~~~~~~~~AAAAAAAAAAAAA")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function MonthCardCell:onExit()
	dump("MonthCardCell:onExit ~~~~~~~~~~~BBBBBBBBBBBBB")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function MonthCardCell:refresh(param)
	dump("MonthCardCell:refresh ~~~~~~~~~~~BBBBBBBBBBBBB")
	self.itemData = param.itemData   -- 月卡对应礼包数据
	-- local monthCard = self.itemData
	local monthCardList = MonthCardController.getInstance():getMonthCardList()  -- 月卡数据
    -- monthData必存在
    self.monthData = monthCardList[self.itemData.id]
	-- 名字
    self.m_lblTitle1:setString(getLang(self.itemData.name));

    local rewardStrList = string.split(self.itemData.gift_show, ";")
    local gift_show = rewardStrList[1]
    -- 先处理组合礼包数据
    if self.monthData.options then
    	local selectIndex = LibaoCommonFunc.getGroupIndexById(self.monthData.mItemId)
    	if rewardStrList[selectIndex] then
    		gift_show = rewardStrList[selectIndex]
    	end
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
    end

    self.m_desTxt:setString(getLang(self.itemData.m_slogan))

    self.canReward = false
    if self.monthData then
    	if self.monthData:canReward() then
    		-- 可领奖
    		self.canReward = true

    		-- 剩余天数
    		self.m_sprRemainNode:setVisible(true)
            local title = getLang("101024")..":"..(self.monthData.mCount - self.monthData.mTimes)
            self.m_lblTitleRemain:setString(title)

            -- 显示为领奖或倒计时
            self:update()
		else
			-- 不可领奖,需购买

			-- 剩余天数隐藏
			self.m_sprRemainNode:setVisible(false)
			local label = LuaController:call("getDollarString", self.itemData.dollar, self.itemData.product_id)
			self.dollarTxt = getLang("101245", label)
			self.m_lblTime:setString(self.dollarTxt)
			self.timeSign:setVisible(false)
			self.m_btnReward:setEnabled(true)
    	end
    end

    -- 背景图
    local pngName = "newMonthCardBg_"..self.itemData.id..".png"
    local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pngName)
    if (ret) then
        self.m_monthCardBg:setSpriteFrame(CCLoadSprite:call("loadResource", pngName))
    else
        self.m_monthCardBg:setSpriteFrame(CCLoadSprite:call("loadResource", "yue_ka.png"))
    end
end

function MonthCardCell:onTouchBegan(x, y)
end
function MonthCardCell:onTouchMoved(x, y)
	
end
function MonthCardCell:onTouchEnded(x, y)
end

function MonthCardCell:update()
	if self.canReward then
		self.m_btnReward:setEnabled(true)
		if self.monthData.mAccepted then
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

function MonthCardCell:onClickReward()
	if self.canReward then
		-- 可领奖
		if self.monthData.mAccepted then
			-- 已领奖
		else
			self.m_btnReward:setEnabled(false)
			MonthCardController.getInstance():getMonthcardReward(self.itemData.id)
		end
	else
		if self.monthData.options then
			self:showGroupInfo()
		elseif self.itemData then
			LiBaoController.getInstance():callPayment(self.itemData.id, 6)
		end
	end
end

function MonthCardCell:touchFunc()
	if self.monthData.options and not self.canReward then
		self:showGroupInfo()
	else
	    local path = "game.activity.57133.57133RewardList"
	    package.loaded[path] = nil

	    local data = {}
	    data.name = self.itemData.name
	    data.tips = getLang("9400842")

	    if self.monthData.options and self.monthData.index then
	    	data.reward = self.monthData.options[self.monthData.index]
	    else
		    data.reward = self.monthData.rewards
		end
	    local view = require(path):create({data})
	    PopupViewController:call("addPopupView", view)

	end
end

function MonthCardCell:showGroupInfo()
	local path = "game.LiBao.MonthCard.MonthCardGroupListView"
    local groupMoreView = Drequire(path):create(self.monthData, self.itemData.name, self.dollarTxt)
    PopupViewController:addPopupView(groupMoreView)
end
------------------------------------------ MonthCardCell End --------------------------------------------

function MonthCardView:create()
	local view = MonthCardView.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function MonthCardView:initView()
	dump(" MonthCardView:initView() ~~~~~~~~~~~~~")
	if self:init(true, 0) == false then
		dump("MonthCardView init error")
    	return false	
	end
	self:setHDPanelFlag(true)
	CCLoadSprite:call("doResourceByCommonIndex", 6, true)
	CCLoadSprite:call("doResourceByCommonIndex", 7, true)
	CCLoadSprite:call("doResourceByCommonIndex", 8, true)
	CCLoadSprite:call("doResourceByCommonIndex", 500, true)
 	CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")

	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/MonthCardView_new.ccbi"
  	local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
	if ccbNode == nil then
		dump("MonthCardView loadccb error")
		return false
	end

	self.ccbNode = ccbNode
	local realSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(realSize)
  	self:addChild(ccbNode)
	self:setTitleName(getLang("101281"))

  	-- 月卡首冲奖励，这版不上
  	self.m_firstRewardNode:setVisible(false)
	local extH = self:call("getExtendHeight")
	if self.m_bIsPad then
  		ccbNode:setScale(2.4)
  	else
		ccbNode:setPositionY(extH)
  	end

	if false then
		-- 保留月卡首冲的显示逻辑
	else
		local offsetH = self.m_firstRewardSize:getContentSize().height
		extH = extH + offsetH
		self.m_contentNode:setPositionY(self.m_contentNode:getPositionY() + offsetH)
	end
	self.m_baseWallNode:setScaleX(1.2)
	local size = self.m_infoList:getContentSize()
	self.m_infoList:setContentSize(CCSize(size.width, size.height + extH))
	addWrapSprite(self.m_baseWallNode, "activity1_wall.png", self.m_infoList:getContentSize().height)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)
  	self:registerTouchFuncs()

    self.m_lblDes:setString(getLang("101021"))
    self.m_tuikuanTxt:setString(getLang("180089"))

    self.new_weeklycard = CCCommonUtilsForLua:isFunOpenByKey("new_weeklycard")
    -- dump("self.new_weeklycard is: "..tostring(self.new_weeklycard))
  	self:initDataView()
    return true
end


function MonthCardView:onEnter()
	dump("MonthCardView enter ~~~~~~~~~~~")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.05, false)
    registerScriptObserver(self, self.initDataView, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.initDataView, MSG_PAY_FAILED)
    registerScriptObserver(self, self.initDataView, GOLDEXCHANGE_SHOW_COMMAND)
    
end

function MonthCardView:onExit()
	dump("MonthCardView onExit ~~~~~~~~~~~")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, MSG_PAY_FAILED)
    unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_COMMAND)
end

function MonthCardView:update(dt)
end

function MonthCardView:onTouchBegan(x, y)
end

function MonthCardView:onTouchMoved(x, y)
end

function MonthCardView:onTouchEnded(x, y)
end

function MonthCardView:initDataView()
	if self.new_weeklycard then
		-- 新版开关
		local monthCardList = MonthCardController.getInstance():getGroupMonthCardList()
		self.monthCardList = monthCardList
		if self._tableviewList then
			self._tableviewList:resetListByNumChange(#self.monthCardList)
		else
			local NewMonthCardCell = Drequire("game.LiBao.MonthCard.NewMonthCardCell")
			local listViewSize = self.m_infoList:getContentSize()
			local function createFunc(index)
		        local item = NewMonthCardCell.new()
		        return item:create({
		            viewSize = listViewSize,
		            itemData = self.monthCardList[index+1],
		        })
		    end

		    local function refreshFunc(cell, index)
		        cell:refresh({
		        	itemData = self.monthCardList[index+1],
		        	})
		    end

		    local function cellSizeFunc(cell, index)
			    local itemSize = NewMonthCardCellSize
		    	return itemSize
		    end

		    local function touchFunc(cell)
		    	cell:touchFunc()
		    end

			self._tableviewList = require("game.utility.TableViewExt").new({
		        size        = listViewSize,
		        direction   = kCCScrollViewDirectionVertical,
		        createFunc  = createFunc,
		        refreshFunc = refreshFunc,
		        -- cellSizeFunc = cellSizeFunc,
		        cellNum     = #self.monthCardList,
		        cellSize    = NewMonthCardCellSize,
		        touchFunc   = touchFunc,

		    })

		    self.m_infoList:addChild(self._tableviewList)
		    self.listViewSize = listViewSize
		end

	else
	    local monthCardList = MonthCardController.getInstance():getMonthCardList()
	    local monthExchangeList = LiBaoController.getInstance():getExchangeItemByType("5")
	    self.monthCardList = {}
	    for key, monthInfo in pairs(monthExchangeList) do
	    	if monthCardList[monthInfo.id] then
	    		self.monthCardList[#self.monthCardList + 1] = monthInfo
	    	else
	    		-- monthcard
	    		dump("monthcard LiBao id["..monthInfo.id.."] is not exit ")
	    	end
	    end
	    dump(self.monthCardList, "self.monthCardList is: ", 10)
	    table.sort(self.monthCardList, function(A, B)
	    		-- 月卡排序，可领奖的在前，可购买在中间，已领奖的在最后，同级别的看order
	    		local orderA = monthCardList[A.id]:canReward() and (monthCardList[A.id].mAccepted and 0 or 200) or 100
	    		local orderB = monthCardList[B.id]:canReward() and (monthCardList[B.id].mAccepted and 0 or 200) or 100

	    		if orderA == orderB then
	    			return A.m_sortorder > B.m_sortorder
	    		else
	    			return orderA > orderB
	    		end
	    	end)

		if self._tableviewList then
			self._tableviewList:resetListByNumChange(#self.monthCardList)
		else
			local listViewSize = self.m_infoList:getContentSize()

			local function createFunc(index)
		        local item = MonthCardCell.new()
		        return item:create({
		            viewSize = listViewSize,
		            itemData = self.monthCardList[index+1],
		        })
		    end

		    local function refreshFunc(cell, index)
		        cell:refresh({
		        	itemData = self.monthCardList[index+1],
		        	})
		    end

		    local function cellSizeFunc(cell, index)
			    local itemSize = MonthCardCellSize
		    	return itemSize
		    end

		    local function touchFunc(cell)
		    	cell:touchFunc()
		    end

			self._tableviewList = require("game.utility.TableViewExt").new({
		        size        = listViewSize,
		        direction   = kCCScrollViewDirectionVertical,
		        createFunc  = createFunc,
		        refreshFunc = refreshFunc,
		        -- cellSizeFunc = cellSizeFunc,
		        cellNum     = #self.monthCardList,
		        cellSize    = MonthCardCellSize,
		        touchFunc   = touchFunc,

		    })

		    self.m_infoList:addChild(self._tableviewList)
		    self.listViewSize = listViewSize
		end
	end
end

function MonthCardView:onPayFinished()

end









return MonthCardView

