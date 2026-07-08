local ActivityBankView = class("ActivityBankView",
    function()
        return PopupBaseView:create()
    end
)
ActivityBankView.__index = ActivityBankView

package.loaded["game.activity.bank.ActivityBankController"] = nil
local ActivityBankController = require("game.activity.bank.ActivityBankController")

-------------------------------------------- rewardRecordCell Start --------------------------------------------
local InvestBankRecordCell = class("InvestBankRecordCell", function()
    return CCTableViewCell:new()
end)
local RecordCellSize = CCSize(640, 100)
function InvestBankRecordCell:create(param)
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""

	ccbiURL = "ccbi/Lua_ActivityBankCell.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		print("ActivityBankView loadccb error")
		return false
	end
	self:setContentSize(RecordCellSize)
	self:addChild(nodeccb)
	nodeccb:setPosition(cc.p(RecordCellSize.width, RecordCellSize.height))

	self.bankGoldData = param.bankGoldData
	self.interval_day = param.interval_day
	self.callBack = param.callBack
	self:refresh(param)
    return self
end

function InvestBankRecordCell:refresh(param)
	self._dataState = param.itemData   --领取状态
	local dayIndex = param.dayIndex
	self.dayIndex = dayIndex    -- 第几天

	self.m_dayLbl:setString(getLang("151132", dayIndex))
	self.m_goldLbl:setString(tostring(self.bankGoldData[dayIndex]))

	local state = 0
	if self._dataState == 0 and self.dayIndex > self.interval_day then
		state = 2
	elseif self._dataState == 0 then
		state = 1
	end

	if state == 1 then
		-- 可领取
		self.m_dayLbl:setColor(cc.c3b(255, 244, 122))
		self.m_goldLbl:setColor(cc.c3b(255, 244, 122))
	else
		self.m_dayLbl:setColor(cc.c3b(172, 136, 98))
		self.m_goldLbl:setColor(cc.c3b(143, 133, 122))
	end

	if state == 0 then
		self.m_rewardBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.m_rewardBtn, getLang("180015"))
	elseif state == 1 then
		self.m_rewardBtn:setEnabled(true)
		CCCommonUtilsForLua:setButtonTitle(self.m_rewardBtn, getLang("180014"))
	else
		self.m_rewardBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.m_rewardBtn, getLang("180014"))
	end
end

function InvestBankRecordCell:onRewardClick()
	self.m_rewardBtn:setEnabled(false)
	self.callBack(self.dayIndex)
end
-------------------------------------------- rewardRecordCell End --------------------------------------------

function ActivityBankView:create(param)
	local view = ActivityBankView.new()
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function ActivityBankView:initView(param)
	if self:init(true, 0) == false then
		print("ActivityBankView init error")
    	return false
	end

	self:setHDPanelFlag(true)
    self:setTitleName(getLang("9400563"))
    -- self:initBtnsFunc()
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)

	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""

	ccbiURL = "ccbi/Lua_ActivityBank.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		print("ActivityBankView loadccb error")
		return false
	end
	self:addChild(nodeccb)
	local winSize = cc.Director:getInstance():getIFWinSize()
	local dh = 0

	if m_bIsPad then
		nodeccb:setScale(2.4)
		-- self.winSize = CCSize()
		self:setContentSize(winSize)
		nodeccb:setPosition((winSize.width-640)*0.5, (winSize.height-852)*0.5)
  		nodeccb:setAnchorPoint(0.5, 0.5)
	else
		self:setContentSize(nodeccb:getContentSize())
		local preHeight = self.m_buildBG:getContentSize().height
        self:changeBGHeight(self.m_buildBG)
        dh = self.m_buildBG:getContentSize().height - preHeight
        local newSize = CCSize(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height + dh)
        self.m_infoList:setContentSize(newSize)

		self.m_investTips:setPositionY(newSize.height*0.95)
		self.m_rewardNode:setContentSize(newSize)
		self.m_rewardNode:setPositionY(newSize.height)
	end

	local scrollView = cc.ScrollView:create()
	local viewSize = self.m_infoList:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height-140)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setPosition(cc.p(50, 130))
    self.m_investNode:addChild(scrollView)
    self.m_scrollView = scrollView

    local ruleContent = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
    ruleContent:setColor(cc.c3b(124, 101, 68))
    ruleContent:setAnchorPoint(cc.p(0, 0))
    ruleContent:setDimensions(viewSize.width - 100, 0)
	scrollView:addChild(ruleContent)
	self.m_ruleContent = ruleContent

	self.m_infoList:setVisible(false)
	local spriteHeight = 852*0.5 + 19 + dh
	self:addWrapSprite(self.bg_nodeLeft, "Activity_bg.png", spriteHeight)
	self:addWrapSprite(self.bg_nodeRight, "Activity_bg.png", spriteHeight)
	self:addWrapSprite(self.bg_nodeCenter, "technology_09.png", spriteHeight)
	
	self.ccbNode = nodeccb
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

    -- self:registerTouchFuncs()
    self.bankData = CCCommonUtilsForLua:getGroupByKey("bank")
    self.m_isInit = true

	CCCommonUtilsForLua:setButtonTitle(self.m_confirmBtn, getLang("9400565"))
    return true
end

function ActivityBankView:addWrapSprite(node, spriteName, height)
	local length = 0
	local sprieHeight
	while (length < height) do
		local spr = CCLoadSprite:createSprite(spriteName)
		sprieHeight = sprieHeight or spr:getContentSize().height
		spr:setAnchorPoint(cc.p(0.5, 1))
		node:addChild(spr)
		spr:setPositionY(0- length)
		length = length + sprieHeight
	end

end

function ActivityBankView:onEnter()
	local function getInfo(data)
		self:onGetDataInfo(data)
	end
	ActivityBankController.getInfo(getInfo)
end

function ActivityBankView:onExit()
	ActivityBankController.clearData()
end

-- function ActivityBankView:onTouchBegan(x, y)
-- 	dump("ActivityBankView onTouchBegan ~~~~~~~~~~~~~~")
-- end

-- function ActivityBankView:onTouchMoved(x, y)
-- 	dump("ActivityBankView onTouchMoved ~~~~~~~~~~~~~~")
-- end

-- function ActivityBankView:onTouchEnded(x, y)
-- 	dump("ActivityBankView onTouchEnded ~~~~~~~~~~~~~~")
-- end

function ActivityBankView:onConfirmClick()
	local gold = GlobalDataCtr.getPlayerGold()
	if self.curBankData.gold > gold then
		LuaController:flyHint("", "", getLang("104912"))
		return
	end
	local text = getLang("9400567", self.curBankData.gold)
	local function confirmFunc()
		-- dump(" 入市认倒霉~~~~~~~~~~ ")
		-- self.showReward = true
		-- self:onGetDataInfo()
		local function callBack(data)
			self:onGetDataInfo(data)
		end
		local id = self.curBankData.id
		ActivityBankController.buyData(id, callBack)
	end
	YesNoDialog:show(text, confirmFunc)
end

function ActivityBankView:onGetDataInfo(tbl)

	self.m_infoList:setVisible(true)

	self.investInfoData = tbl
	if tbl.id_receive then
		self.showReward = true
	else
		self.showReward = false
	end
	self.m_investNode:setVisible(not self.showReward)
	self.m_rewardNode:setVisible(self.showReward)
	self.curBankData = self:getCurBankData(tbl.id_table)
	if tbl.id_receive then
		local state_list = string.split(tbl.id_receive, ";")
		-- 解析id_receive 状态 为state_list
		self.investInfoData.state_list = {}
		for key, value in pairs(state_list) do
			self.investInfoData.state_list[key] = tonumber(value)
		end
	end
	if self.showReward then
		self:setTableViewData()
	else
		-- local tmpData = self.bankData[tostring()]
		if self.curBankData then
			local maxGold = 0
			for key, gold in pairs(self.curBankData.gold_list) do
				maxGold = maxGold + gold
			end
			local txt = getLang("9400564", self.curBankData.gold, self.curBankData.time, maxGold)
			-- self.m_investTips:setString(txt)
			self.m_investTips:setVisible(false)
			self.m_ruleContent:setString(txt)
			local contentSize = self.m_ruleContent:getContentSize()
			self.m_scrollView:setContentSize(contentSize)
			local viewSize = self.m_scrollView:getViewSize()
			if contentSize.height < viewSize.height then
				self.m_scrollView:setTouchEnabled(false)
			end
			self.m_scrollView:setContentOffset(CCPoint(0, viewSize.height - contentSize.height))
		else
			-- dump("data error ~~~~~~~~~")
		end
	end
	-- self.m_investTips:setString("11111111111111111111111111111111ab 我试试 中文")
	
end

function ActivityBankView:getCurBankData(id)
	local bankData = self.bankData[tostring(id)]
	local curBankData
	if bankData then
		curBankData = {}
		curBankData.gold_list = string.split(bankData.interest, ";")
		for key, gold in pairs(curBankData.gold_list) do
			curBankData.gold_list[key] = tonumber(gold)
		end
		curBankData.gold = tonumber(bankData.gold)
		curBankData.time = tonumber(bankData.time)
		curBankData.id = tonumber(id)
		-- curBankData.gold = tonumber(bankData.gold)
	end

	return curBankData
end

function ActivityBankView:getRewardData(pos)
	--  领奖
	local function getReward(data)
		self:onGetDataInfo(data)
		if data.gold then
			local text = getLang("137452")..data.gold..getLang("101134")
			LuaController:flyHint("", "", text)
			GlobalDataCtr.setPlayerGold(data.gold)
		end
	end
	ActivityBankController.getRewardData(pos, getReward)
end

function ActivityBankView:setTableViewData()
	if self._tableviewList then
		self._tableviewList:reloadData()
	else
		local listViewSize = self.m_rewardNode:getContentSize()

		local function createFunc(index)
	        local item = InvestBankRecordCell.new()
	        return item:create({
	            viewSize = listViewSize, 
	            bankGoldData = self.curBankData.gold_list,
	            itemData = self.investInfoData.state_list[index + 1],
	            interval_day = tonumber(self.investInfoData.interval_day) + 1,
	            dayIndex = index + 1,
	            callBack = function(index)  self:getRewardData(index-1) end
	        })
	    end

	    local function refreshFunc(cell, index)
	        cell:refresh({
	        	itemData = self.investInfoData.state_list[index + 1],
	        	dayIndex = index + 1
	        	})
	    end

		self._tableviewList = require("game.utility.TableViewExt").new({
	        size        = listViewSize,
	        direction   = kCCScrollViewDirectionVertical,
	        createFunc  = createFunc,
	        refreshFunc = refreshFunc,
	        cellNum     = #self.investInfoData.state_list,
	        cellSize    = RecordCellSize,
	        -- _scrollFunc = function() self.recordListTime = 3 end
	    })

	    self.m_rewardNode:addChild(self._tableviewList)
	    self.listViewSize = listViewSize
	end
end

return ActivityBankView







