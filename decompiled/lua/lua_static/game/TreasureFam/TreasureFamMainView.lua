
local ShopItemController = Drequire("game.shop.ShopItemController").new()
local TreasureFamMainView = class("TreasureFamMainView", function() return PopupBaseView:call("create") end)
TreasureFamMainView.__index = TreasureFamMainView


function TreasureFamMainView:create()
	local view = TreasureFamMainView.new()
    Drequire("game.TreasureFam.TreasureFamMainView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function TreasureFamMainView:initView(  )
	CCLoadSprite:call("loadDynamicResourceByName", "TreasureFam_face")
	local spr = CCLoadSprite:call("createSprite", "fami_ad.png")
	self.ui.m_picNode:addChild(spr)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)

    -- 基本信息描述滑动
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_listNode:addChild(scrollView)
    self.m_scrollView = scrollView

    self.ui.m_pLabelTTF17:removeFromParentAndCleanup(false)
    scrollView:addChild(self.ui.m_pLabelTTF17)
    self.ui.m_pLabelTTF17:setPosition(cc.p(0, 0))

    local m_contentSize = self.ui.m_pLabelTTF17:getContentSize()
    scrollView:setContentSize(m_contentSize)
    scrollView:setContentOffset(cc.p(0, viewSize.height - m_contentSize.height))
	
	self:refreshView()
end

function TreasureFamMainView:refreshView(  )
	self:setTitleName(getLang("4512000")) 
	TreasureFamManager:getTreasureFamInfo()
	
end

function TreasureFamMainView:setTreasureFamData(params)
	local tbl = dictToLuaTable(params)
	dump(tbl,"TreasureFamMainView:setTreasureFamData1111")
	
	local status = tonumber(tbl.stateType)
	self.statusType = status
	if CCCommonUtilsForLua:isFunOpenByKey("treasure_fam_on_1") then
		if status == 0 then
			self.ui.m_exploreButton:setVisible(true)
			self.ui.m_exploreButton2:setVisible(false)
			self.ui.m_resetButton:setVisible(false)
			self.ui.m_comingSoonLabel:setVisible(false)
		elseif status == 1 then
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_exploreButton2, getLang("4512136")) --4512136=选择矿区
			self.ui.m_exploreButton:setVisible(false)
			self.ui.m_exploreButton2:setVisible(true)
			self.ui.m_resetButton:setVisible(true)
			self.ui.m_resetButton:setEnabled(false)
			self.ui.m_comingSoonLabel:setVisible(false)
		elseif status == 2 then
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_exploreButton2, getLang("4512137")) --4512137=继续采集
			self.ui.m_exploreButton:setVisible(false)
			self.ui.m_exploreButton2:setVisible(true)
			self.ui.m_resetButton:setVisible(true)
			self.ui.m_resetButton:setEnabled(true)
			self.ui.m_comingSoonLabel:setVisible(false)
		end
	else
		self.ui.m_exploreButton:setVisible(false)
		self.ui.m_exploreButton2:setVisible(false)
		self.ui.m_resetButton:setVisible(false)
		self.ui.m_comingSoonLabel:setVisible(true)
	end
	
	local maxLevel = tbl.maxLevel
	local currentLevel = tbl.currentLevel
	local totalCollection = tbl.totalCollection
	local totalRob = tbl.totalRob
	TreasureFamManager:setMaxLevel(tonumber(maxLevel))
	TreasureFamManager:setCurResetTimes(tonumber(tbl.resetTimes))
	TreasureFamManager:setCollectionEndTime(tonumber(tbl.collectionEndTime))
	self.ui.m_desNumLabel1:setString(maxLevel)
	self.ui.m_desNumLabel2:setString(currentLevel)
	self.ui.m_desNumLabel3:setString(totalCollection)
	self.ui.m_desNumLabel4:setString(totalRob) 
	if tbl.open ~= nil and  tbl.open == "0" then
		--宝藏秘境 如果某服务器未开启，下方两个按钮均置灰
		self.ui.m_exploreButton2:setEnabled(false)
		self.ui.m_resetButton:setEnabled(false)
		self.ui.m_exploreButton:setEnabled(false)
	end
end

function TreasureFamMainView:setShopTip()
	local shopTbl = ShopItemController:getShopItemInfo()
    local dataTbl = {}
    self.ui.m_tipSpr:setVisible(false)
    local moneyCount = 0
    local tinfo = ToolController:call("getToolInfoForLua", tonumber("213368"))
	if tinfo then
		moneyCount = tinfo:call("getCNT")
	end
    if shopTbl then
	    for k,v in pairs(shopTbl) do
	    	if v.m_sale_type and tonumber(v.m_sale_type) == 25 and v.m_value_item_num <= moneyCount and v.m_totalBuy < v.m_buy_times_refresh_count then
	    		self.ui.m_tipSpr:setVisible(true)
	    		break
	    	end
	    end
	end
end

function TreasureFamMainView:gotoNextView( params )
	local tbl = dictToLuaTable(params)
	dump(tbl,"TreasureFamMainView:gotoNextView1111")
	local stateType = tonumber(tbl.stateType)
	if stateType == 1 then 
		if tbl.attackLevel then
			local view = Drequire("game.TreasureFam.TreasureFamPortalView"):create(tbl.attackLevel)
			PopupViewController:addPopupInView(view)
		end
	elseif stateType == 2 then 
		local view = Drequire("game.TreasureFam.TreasureFamLevelView"):create(tbl)
		PopupViewController:addPopupInView(view)
	end


end

function TreasureFamMainView:getResetCallback(  )
	local tbl = dictToLuaTable(params)
	PopupViewController:call("removeAllPopupView")
	TreasureFamManager:setCurResetTimes(tonumber(tbl.resetTimes))
	local view = Drequire("game.TreasureFam.TreasureFamMainView"):create()
	PopupViewController:addPopupInView(view)
end

function TreasureFamMainView:onEnter(  )
	ShopItemController:getSellItem("25")
	self:refreshView()
	self:update()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	registerScriptObserver(self, self.setTreasureFamData, "treasure_fam_main_refresh")
	registerScriptObserver(self, self.gotoNextView, "goto_next_treasure_fam_view")
	registerScriptObserver(self, self.getResetCallback, "reset_treasure_fam_complete")
	registerScriptObserver(self, self.setShopTip, ShopItemController.m_getShopItemnotifyKey)
end

function TreasureFamMainView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	unregisterScriptObserver(self, "treasure_fam_main_refresh")
	unregisterScriptObserver(self, "goto_next_treasure_fam_view")
	unregisterScriptObserver(self, "reset_treasure_fam_complete")
	unregisterScriptObserver(self, ShopItemController.m_getShopItemnotifyKey)
end

function TreasureFamMainView:update( dt )
	local collectionEndTime = TreasureFamManager:getCollectionEndTime()
	if collectionEndTime ~= 0 then
		self.ui.m_selfNode:setVisible(true)
		local now = getTimeStamp()
		local remainTime = collectionEndTime/1000 - now
		if remainTime > 0 then 
			self.ui.m_timeLabel:setString(CC_SECTOA(remainTime))
			self.ui.m_selfNode:setVisible(true)
		else
			self.ui.m_selfNode:setVisible(false)
		end
	else
		self.ui.m_selfNode:setVisible(false)
	end
end

function TreasureFamMainView:onRankButton(  )
	if CCCommonUtilsForLua:isFunOpenByKey("treasure_fam_on_1") then
		local view = Drequire("game.rank.PlayerRankListView"):create(11)
		PopupViewController:addPopupInView(view)
	else
		local text = getLang("E100008") 
		YesNoDialog:show(text)	
	end

	-- local view = Drequire("game.TreasureFam.TreasureFamRankSelectView"):create()
	-- PopupViewController:addPopupView(view)
end

function TreasureFamMainView:onShopButton(  )
	if CCCommonUtilsForLua:isFunOpenByKey("treasure_fam_on_1") then
		local view = Drequire("game.TreasureFam.TreasureFamShopView"):create()
		PopupViewController:addPopupInView(view)
	else
		local text = getLang("E100008") 
		YesNoDialog:show(text)	
	end
end

function TreasureFamMainView:onExploreButtonClick(  )
	TreasureFamManager:fromMainToNextView()
end

function TreasureFamMainView:onExploreButton2Click(  )
	TreasureFamManager:fromMainToNextView()
end

-- 9441918=是否重置秘境矿脉？\n本次重置免费
-- 9441919=您有在采集的部队\n是否结束本次采集并重置秘境
function TreasureFamMainView:onResetButtonClick(  )
	if TreasureFamManager.m_freeResetTimes <= TreasureFamManager.m_curResetTimes then
		local view = Drequire("game.TreasureFam.TreasureFamBuyRobTimesView"):create(0,1)
		PopupViewController:addPopupView(view)
	else
		local text1 = getLang("9441918")
		local text2 = getLang("9441919")
		local function confirmReset2()
			TreasureFamManager:resetTreasureFam( )
		end
		local function confirmReset1()
			if self.statusType and self.statusType == 2 then --已经在采矿中 
				local dia = YesNoDialog:call("show", text2, cc.CallFunc:create(confirmReset2))
			else
				TreasureFamManager:resetTreasureFam( )
			end
		end
		local dia = YesNoDialog:call("show", text1, cc.CallFunc:create(confirmReset1))
	end
end

function TreasureFamMainView:onTouchBegan( x,y )
	return true	
end

function TreasureFamMainView:onTouchMoved( x,y )
	
end

function TreasureFamMainView:onTouchEnded( x,y )
	
end

return TreasureFamMainView