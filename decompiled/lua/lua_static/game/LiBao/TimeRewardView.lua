local TimeRewardView = class("TimeRewardView",
    function()
        return PopupBaseView:create()
    end
)
TimeRewardView.__index = TimeRewardView

local LOG_REWARD_BIGSELL = "logRewardBigSell"  --点击左下角进入领奖打点

---------------------------------------MonthCard Start --------------------------------------------
local newMonthCardCellSize = CCSize(516, 250)
local newMonthCardCell = class("newMonthCardCell", function()
    return CCTableViewCell:new()
end)

function newMonthCardCell:create(param)
	--dump(" newMonthCardCell is ~~~~~~~ create ~~~")
	--初始化界面
	self:setContentSize(newMonthCardCellSize)

	-- self.clipNode = CCClipNode:call("create", newMonthCardCellSize.width, newMonthCardCellSize.height)
	self.clipNode = cc.Node:create()
	local tnode = tolua.cast(self.clipNode, "cc.Node")
	tnode:setAnchorPoint(cc.p(0, 0))
	self:addChild(tnode)
	local  proxy = cc.CCBProxy:create()
	ccbiURL = "ccbi/Lua_TimeRewardMonthCell.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
	if nodeccb == nil then
		Dprint("ActivityBankView loadccb error")
		return false
	end
	tnode:addChild(nodeccb)
	registerNodeEventHandler(self)

	self:refresh(param)

	return self
end

function newMonthCardCell:onEnter()
	--dump("newMonthCardCell:onEnter ~~~~~~~~~~~AAAAAAAAAAAAA")
    -- self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function newMonthCardCell:onExit()
	--dump("newMonthCardCell:onExit ~~~~~~~~~~~BBBBBBBBBBBBB")
	-- self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function newMonthCardCell:refresh(param)
	--dump("newMonthCardCell:refresh ~~~~~~~~~~~BBBBBBBBBBBBB")
	self.itemData = param.itemData   -- 月卡对应礼包数据
	local maxNum = #self.itemData.data
	local goldItem = self.itemData.data[maxNum].goldItem
	-- 名字
    self.m_lblTitle1:setString(getLang(goldItem.name))

    -- 奖励物品icon
    local rewardStr = string.split(goldItem.gift_show, "|")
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

    self.m_desTxt:setString(getLang(goldItem.m_slogan))
    local desSize = self.m_desTxt:getContentSize()
    self.m_desBg:setScaleY((desSize.height + 6)/26)

    -- monthData必存在
    self.monthData = self.itemData.data[maxNum].monthData
    -- 背景图

    local pngName = "newMonthCardBg_"..goldItem.popup_image..".png"
    local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pngName)
    if not ret then
    	pngName = "newMonthCardBg_"..goldItem.id..".png"
    	ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pngName)
    end

    local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pngName)
    if (ret) then
        self.m_monthCardBg:setSpriteFrame(CCLoadSprite:call("loadResource", pngName))
    else
        self.m_monthCardBg:setSpriteFrame(CCLoadSprite:call("loadResource", "yue_ka.png"))
    end
    -- local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pngName)
    -- if not frame then
    -- 	frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("yue_ka.png")
    -- end
    local frame = self.m_monthCardBg:getSpriteFrame()
    local rote = frame:isRotated()
    local oriRect = frame:getRect()

    local posx = oriRect.x
    local posy = oriRect.y

    self.m_monthCardBg:setTextureRect(cc.rect(posx, posy, newMonthCardCellSize.width, newMonthCardCellSize.height), rote, newMonthCardCellSize)

end

function newMonthCardCell:touchFunc()
	-- local tbl = 
	-- local monthCardList = MonthCardController.getInstance():getMonthCardList()
	local maxNum = #self.itemData.data
	local monthData = self.itemData.data[maxNum].monthData
	local goldItem = self.itemData.data[maxNum].goldItem
	if monthData.options then
		local path = "game.LiBao.MonthCard.MonthCardGroupListView"
	    local groupMoreView = Drequire(path):create(self.monthData, goldItem.name)
	    PopupViewController:addPopupView(groupMoreView)
	else
	    local path = "game.activity.57133.57133RewardList"
	    local data = {}
	    data.name = goldItem.name
	    data.tips = getLang("9400842")

	    data.reward = self.monthData.rewards
	    local view = Drequire(path):create({data})
	    PopupViewController:call("addPopupView", view)
	end
end
------------------------------------------ newMonthCardCell End --------------------------------------------

function TimeRewardView:create(dict)
	local view = TimeRewardView.new()
	if view:initView(dict) == false then
		return nil
	end
  	return view
end

function TimeRewardView:initView(dict)
	if self:init(true, 0) == false then
		Dprint("TimeRewardView init error")
    	return false	
	end

	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 310, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 509, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
 	CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/Lua_TimeRewardView.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		Dprint("TimeRewardView loadccb error")
		return false
	end
	local realSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(realSize)
	local ccbSize = nodeccb:getContentSize()
  	self:addChild(nodeccb)
  	if self.m_bIsPad then
  		nodeccb:setScale(2.4)
  		nodeccb:setPosition(cc.p((realSize.width - ccbSize.width)*0.5, (realSize.height -ccbSize.height)*0.5))
  	else
  		nodeccb:setPosition(cc.p(0, (realSize.height -ccbSize.height)*0.5))
  	end

  	self.ccbNode = nodeccb
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	self:registerTouchFuncs()
  	
  	self.m_dailyRwdTitile:setString(getLang("101030"))

  	CCCommonUtilsForLua:setButtonTitle(self.m_gotoMonthBtn, getLang("106228"))

  	self:initTimeReward()
  	self:initMonthListView()

    return true
end

function TimeRewardView:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	self:onPlayEnterFrame()
end

function TimeRewardView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function TimeRewardView:onTouchBegan(x, y)
	self.touchType = 0
	if touchInside(self.m_touchNode, x, y)==false then
		self.touchType = 1
		return true
	end
	return false
end
function TimeRewardView:onTouchMoved(x, y)
	
end

function TimeRewardView:onTouchEnded(x, y)
	if self.touchType == 1 and touchInside(self.m_touchNode, x, y)==false then
		self:onClickClose()
	end
end

function TimeRewardView:onClickClose()
	PopupViewController:comFunc("removeLastPopupView", 0)
end


function TimeRewardView:update(dt)
	self:updateTimeRewardTime()
end

--------------------------------------------- 在线奖励模块Start ---------------------------------------------------------
function TimeRewardView:initTimeReward()
	local portAct = PortActController:call("getInstance")
	local rewardInfo = portAct:call("getRewardInfo")
	local endTime = portAct:call("getRemainTimes")

	if rewardInfo == "" then
		-- 无效的在线奖励，隐藏node
		return
	end

	local tmp = string.split(rewardInfo, "|")
	local rewardData = string.split(tmp[1], ",")
	dump(rewardData)
	if rewardData[1] == "goods" then
		CCCommonUtilsForLua:createGoodsIcon(tonumber(rewardData[2]), self.m_timeBgNode, CCSize(86, 86))
		local nums = tonumber(rewardData[3])
		if nums > 1 then
			self.m_dailyItemNum:setString("X"..nums)
			self.m_dailyItemNum:setVisible(true)
		else
			self.m_dailyItemNum:setVisible(false)
		end
		local nameStr = CCCommonUtilsForLua:call("getPropById", tostring(rewardData[2]), "name")
		self.m_dailyItemTitile:setString(getLang(nameStr))
	end

	self:updateTimeRewardTime()
end

function TimeRewardView:updateTimeRewardTime()
	local endTime = PortActController:call("getInstance"):call("getRemainTimes")
	local curTime = LuaController:call("getTimeStamp")
	local leftTime = endTime - curTime
	if leftTime <= 0 then
		self.m_dailyRwdBtn:setEnabled(true)
		CCCommonUtilsForLua:setButtonTitle(self.m_dailyRwdBtn, getLang("180153"))
	else
		self.m_dailyRwdBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.m_dailyRwdBtn, format_time(leftTime))
	end
end

function TimeRewardView:onDailyRwdBtnClick()
    
    AllianceManager:call("getInstance"):call("showRecAlliance")

    PortActController:call("getInstance"):call("startTimeRwd")
    self.m_dailyRwdBtn:setEnabled(false)
    PopupViewController:call("getInstance"):call("removeLastPopupView")
end
--------------------------------------------- 在线奖励模块End ---------------------------------------------------------


function TimeRewardView:initMonthListView()
    -- local monthCardList = MonthCardController.getInstance():getMonthCardList()
    -- local monthExchangeList = LiBaoController.getInstance():getExchangeItemByType("5")
    -- self.monthCardList = {}
    -- for key, monthInfo in pairs(monthExchangeList) do
    -- 	if monthCardList[monthInfo.id] then
    -- 		self.monthCardList[#self.monthCardList + 1] = monthInfo
    -- 	end
    -- end
    self.monthCardList = MonthCardController.getInstance():getGroupMonthCardList()

	local listViewSize = self.m_listNode:getContentSize()

    if not self.m_pageNode then
    	self.m_pageNode = cc.Node:create()
    	self.m_listNode:addChild(self.m_pageNode, 2)
    	self.m_pageNode:setPosition(cc.p(listViewSize.width*0.5, 15))
    	local num = #self.monthCardList
	    if num == 0 then
	        num = 1
	    end
	    local offsetX = 30
	    local startX = 0 - (num-1)*0.5*offsetX
	    self.m_pageNode:removeAllChildren()
	    for i = 1, num do
	        local spr = CCLoadSprite:call("createSprite", "Gold_02_gold_new.png")
	        self.m_pageNode:addChild(spr)
	        spr:setPositionX(startX + offsetX*(i-1))
	        spr:setTag(i)
	    end
	    local spr = CCLoadSprite:call("createSprite", "Gold_01_gold_new.png")
	    self.m_pageNode:addChild(spr)
	    self.m_pageflag = spr
	    if self.curMoveIndex then
	        spr:setPositionX(self.m_pageNode:getChildByTag(self.curMoveIndex+1):getPositionX())
	    else
	        spr:setPositionX(0)
	    end
    end

	if self.m_tableViewList then
		self.m_tableViewList:resetListByNumChange(#self.monthCardList)
	else

		local function createFunc(index)
	        local item = newMonthCardCell.new()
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
		    local itemSize = newMonthCardCellSize
	    	return itemSize
	    end

	    local function cellTouchedEvent(cell)
	    	cell:touchFunc()
	    end

	    local function cellMoveEvent(cell, index)
            self.m_pageflag:setPositionX(self.m_pageNode:getChildByTag(index+1):getPositionX())
            self.curMoveIndex = index
            self:recoverScroll()
	    end

		self.m_tableViewList = require("game.utility.TableViewCircle").new({
	        size        = listViewSize,
	        direction   = kCCScrollViewDirectionHorizontal,
	        createFunc  = createFunc,
	        refreshFunc = refreshFunc,
	        -- cellSizeFunc = cellSizeFunc,
	        cellNum     = #self.monthCardList,
	        cellSize    = newMonthCardCellSize,
            cellMoveEvent = cellMoveEvent,
            cellTouchedEvent = cellTouchedEvent,
	    })
        --dump(self.m_tableViewList, " m_tableViewList create ~~~~~~~~~" )

	    self.m_listNode:addChild(self.m_tableViewList)
	    self.listViewSize = listViewSize
	end
end

function TimeRewardView:onGoToMonthClick()
	-- body
	self:onClickClose()
	if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
        CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
	else
		local view = MonthCardView:call("create")
		PopupViewController:addPopupInView(view)
	end

end

function TimeRewardView:onPlayEnterFrame()
    local function delayFunc()
        if self.m_tableViewList then
            self.m_tableViewList:moveNextCell(self.curMoveIndex + 1)
        end
        self:onPlayEnterFrame()
    end
    if #self.monthCardList > 1 then
        self:stopAllActions()
        runTimeDelayFunc(self, delayFunc, 4)
    end
end

function TimeRewardView:recoverScroll()
    self:stopScroll()
    self:onPlayEnterFrame()
end

function TimeRewardView:stopScroll()
    self:stopAllActions()
end

return TimeRewardView



