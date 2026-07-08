-- 天空之境-探索2
local TheHeavensDiscoveryViewV2 = class("TheHeavensDiscoveryViewV2", function( )
	return PopupBaseView:create()
end)

local tabState = {
    Reward				= 1, -- 奖励预览
	Explore				= 2, -- 空岛搜索
    Format				= 3, -- 编队
	Renovation			= 4, -- 改造
}

function TheHeavensDiscoveryViewV2:create(toView, lastInfoData, goPara)
	local view = TheHeavensDiscoveryViewV2.new()
	Drequire("game.TheHeavens.TheHeavensDiscoveryViewV2_ui"):create(view, 0)
	if view:initView(toView, lastInfoData, goPara) then return view end
end

function TheHeavensDiscoveryViewV2:initView(toView, lastInfoData, goPara)
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensIsland1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensIsland2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "skyGuide_face")
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()

	self.selectedTab = tabState.Explore--默认
	self.m_lastInfoData = lastInfoData
	self.selectedPageIdx = 2

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("176036")) 
	self.ui.m_guideTest:setVisible(utils.isTestServer() and isFunOpenByKey('home_icons_testshow'))--引导test入口
	if not CCCommonUtilsForLua:isFunOpenByKey("sky_city_v2") then
		self.ui.m_switch3:setVisible(false)
		local posXTbl = {430,200,100}
		for index = 1, 3 do
			if index~=3 then
				self.ui["m_switch"..index]:setPositionX(posXTbl[index])
			end
		end
	end
	local x,y= self.ui.m_switch2:getPosition()
	self.ui.m_selectLight:setPositionX(x)
	
	LuaScriptGuideController:getInstance():addUI("SkyLevelUp_Btn", self.ui.m_switch1)
	LuaScriptGuideController:getInstance():addUI("SkyHome_Main_Btn", self.ui.m_switch3)
	LuaScriptGuideController:getInstance():addUI("SkyExplore_Reward_Btn", self.ui.m_btnTab1)
	LuaScriptGuideController:getInstance():addUI("SkyExplore_Hero_Btn", self.ui.m_btnTab3)
	LuaScriptGuideController:getInstance():addUI("SkyExplore_Skill_Btn", self.ui.m_btnTab4)
	LuaScriptGuideController:getInstance():addUI("SkyExplore_Island_Btn", self.ui.m_btnChooseIsland)
	LuaScriptGuideController:getInstance():addUI("SkyExplore_Start_Btn", self.ui.m_btnStartExplore)
	local exploreGuideId = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_guide_new", "k2")
	if not string.isNilOrEmpty(exploreGuideId) then
		LuaScriptGuideController:getInstance():push(exploreGuideId)
	end
	self:updateSkyCityOpen()

	-- 前往指定岛屿
	if not string.isNilOrEmpty(goPara) then
		self:openIsLandChooseViewById(goPara)
	end
	registerTouchHandler(self)
	return true
end

function TheHeavensDiscoveryViewV2:initData()
	self.thCtrl:getLevelConfig()
	self.thCtrl.addItemBuff = 1 + CCCommonUtilsForLua:call("getStateEffectValueByNum", 5971)/100

	self.landId = ""
	self.endTime = 0
	self.exploreLv = 0
	self.exploreRewardData = {}
	self.chooseHeadNum = 3 -- 选择英雄槽位数量
	self.chooseDragonNum = 1  -- 选择龙槽位数量
	self.chooseGeneral = {} 
	self.chooseDragon = {}
	self.unlockGeneralNum = 0 
	self.unlockDragonNum = 0 
	self.fightPower = 0
	self.fightTotalPower = 0
	self.powerRefreshCdTime = 0
	self.rewardBuffPer = 0
	self.armyType = ""
	self.exploreNum = 1 -- 探索次数默认1
	self.exploreMaxCount = 1 -- 探索次数上限
	self.playingAni = false
	self.sky_city_guide = ""
	self.chooseHeroGuideId = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_guide_new", "k4")
	self.chooseRewardGuideId = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_guide_new", "k5")
end

function TheHeavensDiscoveryViewV2:sendCmdGetData()
	self.thCtrl:requestTheHeavensInfoData()
end

function TheHeavensDiscoveryViewV2:updateNumber()
	self.m_toolChange = true
end

function TheHeavensDiscoveryViewV2:onCloseGetView()
	if self.m_toolChange then
		self:sendCmdGetData()
	end
end

function TheHeavensDiscoveryViewV2:onEnter()
	UIComponent:call("showPopupView", 1)
	UIComponent:call('hideReturnBtn')
	registerScriptObserver(self, self.updateView, "MsgTheHeavensInfoCommand")--页面信息
	registerScriptObserver(self, self.getExporeRewardBack, "MsgTheHeavensGetExporeRewardCommand")--领取探索奖励
	registerScriptObserver(self, self.startExploreBack, "MsgTheHeavensStartExporeCommand")--开始探索
	registerScriptObserver(self, self.sendCmdGetData, "MsgTheHeavensLvUpgradeCommand")--玩家升级
	registerScriptObserver(self, self.updateSelectReward, "MsgTheHeavensChooseRewardCell")--选奖励
	registerScriptObserver(self, self.refreshIsLand, "MsgTheHeavensChooseIslandCommand")
	registerScriptObserver(self, self.updateView, "MsgTheHeavensRefreshFormationCommand")
	registerScriptObserver(self, self.updateSelectHeroorDragon, "MsgTheHeavensSelectHeroorDragon")
	registerScriptObserver(self, self.updateSelectHeroorDragonBack, "MsgTheHeavensChooseHeroCommand")
	registerScriptObserver(self, self.updateSelectHeroorDragonBack, "MsgTheHeavensChooseDragonCommand")
	registerScriptObserver(self, self.updateView, "MsgTheHeavensReformCommand")
	registerScriptObserver(self, self.updateSkyCityOpen, "Msg_SkyHome_Open")
	registerScriptObserver(self, self.openView, "Msg_SkySwitch_OpenView")
	registerScriptObserver(self,self.updateNumber, MSG_TOOL_CHANGE)
	ToolController:getItemGetMethodViewExitEvent():add(self.onCloseGetView, self)
	
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end      
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))   
	self:initData()
	-- 强制刷新
	self:sendCmdGetData()     
end

function TheHeavensDiscoveryViewV2:onExit()
	unregisterScriptObserver(self, "MsgTheHeavensInfoCommand")
	unregisterScriptObserver(self, "MsgTheHeavensGetExporeRewardCommand")
	unregisterScriptObserver(self, "MsgTheHeavensStartExporeCommand")
	unregisterScriptObserver(self, "MsgTheHeavensLvUpgradeCommand")
	unregisterScriptObserver(self, "MsgTheHeavensChooseRewardCell")
	unregisterScriptObserver(self, "MsgTheHeavensChooseIslandCommand")
	unregisterScriptObserver(self, "MsgTheHeavensRefreshFormationCommand")
	unregisterScriptObserver(self, "MsgTheHeavensSelectHeroorDragon")
	unregisterScriptObserver(self, "MsgTheHeavensChooseHeroCommand")
	unregisterScriptObserver(self, "MsgTheHeavensChooseDragonCommand")
	unregisterScriptObserver(self, "MsgTheHeavensReformCommand")
	unregisterScriptObserver(self, "Msg_SkyHome_Open")
	unregisterScriptObserver(self, "Msg_SkySwitch_OpenView")
	
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	ToolController:getItemGetMethodViewExitEvent():remove(self.onCloseGetView, self)
	
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function TheHeavensDiscoveryViewV2:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensDiscoveryViewV2:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	if self.selectedTab ~= tabState.Explore then 
		self:updateViewByTag(tabState.Explore)
	end
end

function TheHeavensDiscoveryViewV2:updateData(tbl)
	self.m_lastInfoData = self.thCtrl:getInfo()
	if tbl.exploreLv ~= nil then
		self.exploreLv = atoi(tbl.exploreLv)
	end
	if tbl.landId then
		self.landId = tbl.landId
	end
	if tbl.forceLandId then
		self.landId = tbl.forceLandId
	end
    if tbl.state then 
        self.exploreStatus = atoi(tbl.state) --  探索状态（0：未开始，1：进行中，2：完成未领奖（领奖后触发下一轮））
    end
	if tbl.endTime then  -- 探索结束时间
        self.endTime = atoi(tbl.endTime)
    end
	if tbl.chooseGeneral then --选择的英雄
		for _, value in pairs(tbl.chooseGeneral) do
			self.chooseGeneral[tonumber(value.index)] = value
		end
	end
	if tbl.chooseDragon then --选择的龙
		self.chooseDragon = tbl.chooseDragon
	end
	if tbl.unlockGeneralNum then --解锁的英雄槽位数
		self.unlockGeneralNum = tonumber(tbl.unlockGeneralNum)
	end
	if tbl.unlockDragonNum then --解锁的龙槽位数
		self.unlockDragonNum = tonumber(tbl.unlockDragonNum)
	end
    if tbl.powerRefreshCdTime ~= nil then -- 刷新编队的cd结束时间
	    self.powerRefreshCdTime = atoi(tbl.powerRefreshCdTime)
	end
    if tbl.fightPower ~= nil then -- 编队战力
	    self.fightPower = tonumber(tbl.fightPower)
	end
	if tbl.armyType ~= nil then -- 编队兵种
	    self.armyType = tbl.armyType
	end
	if tbl.sky_city_guide ~= nil then -- 家园引导
	    self.sky_city_guide = tbl.sky_city_guide
	end
	if tbl.exploreNum ~= nil then -- 上次探索次数
	    self.exploreNum = tbl.exploreNum == "0" and 1 or tonumber(tbl.exploreNum)
	end
end

function TheHeavensDiscoveryViewV2:updateView(params, isRefreshLand)
	local tbl = type(params) == 'table' and params or dictToLuaTable(params)
	self:updateData(tbl)
	
	if self.exploreStatus ~= 2 then
		require("game.TheHeavens.TheHeavensRedDotMgr").getInstance():removeDot("_heavenRdRwd")
	end
	if self.exploreStatus ~= 1 then
		self:updateExploreStatusText()
	end
	self:updateTime(1)
	self:updateMonthCardTip()
	
	if not self.m_rewardTableView then
		self:updateTabReward()
	end
	self:updateViewByTag(self.selectedTab, params, isRefreshLand)

	if not tbl.isRewardBack then
		self:updateSkyCityOpen()
	end

	if self.m_gotoOpenTag3 then
		self.m_gotoOpenTag3 = false
		self.thCtrl:changeTabByIndex(self.selectedPageIdx, 3, self.m_lastInfoData, self)
	end
end

function TheHeavensDiscoveryViewV2:updateTime(dt)
	local now = WorldController:call("getInstance"):call("getTime")
    if self.endTime and self.endTime >= 0 and self.endTime > now then
        local leftTime = self.endTime/1000 - now/1000
		self:updateExploreStatusText(leftTime)
	else
		if (self.exploreStatus == 1 and now - self.endTime < 1500) then
			self:sendCmdGetData()
		end
    end

	if self.selectedTab == tabState.Format then
		if self.powerRefreshCdTime > 0 and self.powerRefreshCdTime > now then
			local cdLeftTime = self.powerRefreshCdTime - now
			self.ui.m_btnRefreshPower:setEnabled(cdLeftTime<=0)
			CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_btnRefreshPowerSpr, cdLeftTime>0)
		else
			self.ui.m_btnRefreshPower:setEnabled(true)
			CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_btnRefreshPowerSpr, false)
		end
	end
end

function TheHeavensDiscoveryViewV2:updateExploreStatusText(leftTime)
	local statusId = self.exploreStatus == 1 and "52027149" or "52027150"
	local text = "<s 20><c 00ff00ff>"..getLang(statusId).."<c 00ff00ff>"
	local desc = getLang(statusId)
	if self.exploreStatus == 1 then
		text = "<s 20><c efdca3ff>"..getLang(statusId).." <c ffffffff>"..CC_SECTOA(leftTime)
		desc = getLang(statusId).." "..CC_SECTOA(leftTime)
	end
	local tempLb = cc.Label:createWithSystemFont(desc, "Helvetica", 20)
	local width = tempLb:getContentSize().width
	width = width > 200 and 200 or width +10
	local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
	self.ui.m_statusDesc:removeAllChildren()
	self.ui.m_statusDesc:addChild(contentLabel)
end

function TheHeavensDiscoveryViewV2:updateSkyCityOpen()
	local skyCityOpen = self.thCtrl:checkSkyCityOpen(self.sky_city_guide)
	self.ui.m_btnLock3:setVisible(not skyCityOpen)
end

---------------------------- 探索-奖励预览单元 start----------------------------
local TheHeavensRewardCellSuper = Drequire("game.TheHeavens.TheHeavensRewardCell")
local TheHeavensRewardCell = class('TheHeavensRewardCellV2', TheHeavensRewardCellSuper)
function TheHeavensRewardCell:create(data, idx, iconSize, parentView)
    local ret = TheHeavensRewardCell.new()
	Drequire("game.TheHeavens.TheHeavensRewardCell_ui"):create(ret)
	if ret:initView(data, idx, iconSize, parentView) then
		return ret
    end
    return nil
end

function TheHeavensRewardCell:setData(info, idx, iconSize)
	TheHeavensRewardCellSuper.setData(self, info, idx, iconSize)
	self.ui.m_lockSpr:setVisible(self.ui.m_lblName:isVisible())
end

function TheHeavensRewardCell:initView(data, idx, iconSize, parentView)
	TheHeavensRewardCellSuper.initView(self, data, idx, iconSize, parentView)
	self.ui.m_lblName:setContentSize(cc.size(60, 20))
	return true
end
---------------------------- 探索-奖励预览单元 end----------------------------
local gridRowNum = 4
function TheHeavensDiscoveryViewV2:gridAtIndex(tab, idx)
	if (idx >= #self.m_rewardData) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_rewardData[idx + 1]
	data.rewardBuff = 1 + self.rewardBuffPer/100
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(data, idx, 65) end
	else
	 	local node = TheHeavensRewardCell:create(data, idx, 65, self)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function TheHeavensDiscoveryViewV2:numberOfCellsInTableView(tab)
	local cellNum = #self.m_rewardData
	return math.floor(cellNum /gridRowNum + (cellNum % gridRowNum == 0 and 0 or 1))
end

function TheHeavensDiscoveryViewV2:numberOfGridsInCell(tab)
	return gridRowNum
end

function TheHeavensDiscoveryViewV2:gridSizeForTable(tab)
	return 85, 85
end

-- 奖励
function TheHeavensDiscoveryViewV2:createRewardTableView()
	self.ui.m_layerReward:removeAllChildren()
	if not self.m_rewardTableView then
		local listSize = self.ui.m_layerReward:getContentSize()
		local delegate = {}
		delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
		delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
		delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
		delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

		self.m_rewardTableView = require("game.utility.TableViewMultiCol").new(listSize)
		self.m_rewardTableView:setDelegate(delegate)
		self.m_rewardTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_rewardTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_rewardTableView:setPositionX(15)
		self.ui.m_layerReward:addChild(self.m_rewardTableView)
	end
end

function TheHeavensDiscoveryViewV2:updateIsLand()
	local landCfg = self.thCtrl:getLandCfgById(self.landId)
	self.ui.m_islandBtn:setVisible(self.selectedTab ~= tabState.Explore)
	local titleStr = landCfg and getLang(landCfg.name) or ""
	if self.selectedTab == tabState.Reward then
		titleStr = getLang("52691121")
	elseif self.selectedTab == tabState.Format then
		titleStr = getLang("52691122")
	elseif self.selectedTab == tabState.Renovation then
		titleStr = getLang("52691123")
	end
	local showTitle = not string.isNilOrEmpty(titleStr)
	self.ui.m_title:setVisible(showTitle)
	self.ui.m_lbTitle:setString(titleStr)

	if not landCfg then return end
	self.exploreMaxCount = landCfg.exploreMaxCount
	if not string.isNilOrEmpty(landCfg.pic) then
		local sf = CCLoadSprite:call("getSF", landCfg.pic..".png")
		if sf then
			self.ui.m_islandSpr:setSpriteFrame(sf)
			self.ui.m_islandSprAni:setSpriteFrame(sf)
		end
	end
	local lbTitleWidth = self.ui.m_lbTitle:getContentSize().width
	local aPosX = 0
	local showArmyNode = (not string.isNilOrEmpty(landCfg.army_type)) and self.selectedTab == tabState.Explore
	if showArmyNode then
		self.ui.m_lbTitle:setPositionX(-20)
		aPosX = lbTitleWidth-20
	else
		self.ui.m_lbTitle:setPositionX(0)
	end
	self:setArmyIcon(self.ui.m_armyNode1, self.ui["m_armyIcon1"], landCfg.army_type, aPosX)
	self.ui.m_armyNode1:setVisible(showArmyNode)
end

function TheHeavensDiscoveryViewV2:setArmyIcon(armyNode,iconNode,armyType,posX)
	local showArmyNode = not string.isNilOrEmpty(armyType) and armyType~="0"
	showArmyNode = false --屏蔽兵种标识
	armyNode:setVisible(showArmyNode)
	armyNode:setPositionX(posX or 0)
	if showArmyNode then
		local armyTypeArr = {1,3,5,7}
		local armPic = string.format("Icon_army_type%d.png", armyTypeArr[atoi(armyType)])
		local _iconFrame =  CCLoadSprite:call("getSF", armPic)
		if _iconFrame then
			iconNode:setSpriteFrame(_iconFrame)
		end  
	end
end

-- 奖励预览
function TheHeavensDiscoveryViewV2:updateTabReward()
	if not self.m_rewardTableView then
		self:createRewardTableView()
	end
	self.m_rewardData = self.thCtrl:getPositionReward(self.thCtrl.chooseRw, self.exploreLv)
	self.m_rewardTableView:reloadData()
end

-- 空岛搜索
function TheHeavensDiscoveryViewV2:updateTabExplore()
	self.exploreRewardData = self.thCtrl:getExploreRewards(self.landId)
	self.ui.m_exploreNeedNode:setVisible(not table.isNilOrEmpty(self.exploreRewardData))
	if self.m_exploreTableView then
		self.m_exploreTableView:reloadData()
	else
		self:createExploreTableView()
	end

	-- 岛屿难度
	local hardLevel,hardLevelName = self.thCtrl:getHardLevelByPower(self.fightTotalPower,1,self.landId)
	if hardLevel ~= nil then
		self.ui.m_lblDifficulty:setString(hardLevelName)
		local hardLevelPic = self.thCtrl:getHardLevelPic(hardLevel)
		local hardBgFrame = CCLoadSprite:call("loadResource", hardLevelPic)
		if hardBgFrame then			
			self.ui.m_difficultyBg:setSpriteFrame(hardBgFrame)
		end
	end
end

-- 探索编队
function TheHeavensDiscoveryViewV2:updateTabFormat()
	self:updateFormatHero()
	self:updateFormatDragon()
	self:setArmyIcon(self.ui.m_armyNodeFormat, self.ui.m_armyIconFormat, self.armyType)
end

-- 探索改造
function TheHeavensDiscoveryViewV2:updateTabRenovation()
	local skyDeviceBaseData = self.thCtrl:getSkyDeviceBase()
	local cellClass = Drequire("game.TheHeavens.TheHeavensRenovationCell")
	for key, value in pairs(skyDeviceBaseData) do
		local node = self.ui["m_pos"..value.pos_index]
		local tagIdx = 1000+tonumber(value.pos_index)
		if node then
			local cnode = node:getChildByTag(tagIdx)
			if not cnode then
				cnode = cellClass:create(value,value.pos_index)
				cnode:setTag(tagIdx)
				node:addChild(cnode)
			else
				cnode:refreshNode(value,value.pos_index)
			end
		end
	end
end

function TheHeavensDiscoveryViewV2:onTabClick(pSender, event)
	local tag = pSender:getTag()
	if tag == self.selectedTab then return end
	self:updateViewByTag(tag, self.m_lastInfoData)
end

function TheHeavensDiscoveryViewV2:updateViewByTag(tag, params, isRefreshLand)
	self.selectedTab = tag
	local tBtnNode = self.ui["m_btnTab"..tag] 
	if tBtnNode then
		local scaleNum = (tag == tabState.Explore) and 0.5 or 0.78
		local curTabSelectSpr = self.ui.m_tabSelectSpr
		curTabSelectSpr:setPosition(tBtnNode:getPosition())
		curTabSelectSpr:setScale(scaleNum)
		self.ui.m_tabSelectSpr:setVisible(tag ~= tabState.Explore)
	end
	for index = 1, 4 do
		self.ui["m_tabNode"..index]:setVisible(index == tag)
	end
	self.ui.m_grayBgSpr:setVisible(tag ~= tabState.Explore)
	self.ui.m_lblStatusNode:setVisible((self.exploreStatus == 1 or self.exploreStatus == 2) and self.selectedTab == tabState.Explore)
	self.ui.m_btnStartExplore:setVisible((self.exploreStatus == 0 or self.exploreStatus == 1) and self.selectedTab == tabState.Explore)
	self:setEnabledGray(self.ui.m_btnStartExplore, self.exploreStatus == 0)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnStartExplore, (self.exploreStatus == 0 and getLang("52027144") or getLang("52027149"))) 
	local canGetReward = self.exploreStatus == 2 and self.selectedTab == tabState.Explore
	self.ui.m_btnGetReward:setVisible(canGetReward)
	self:setEnabledGray(self.ui.m_btnGetReward, canGetReward)
	
	self.ui.m_exploreTimeNode:setVisible(self.exploreStatus == 0 and self.selectedTab == tabState.Explore)
	local showRed = cc.UserDefault:getInstance():getBoolForKey("TheHeaven_FightLogRed", false)
	self.ui.m_sprRedPotRz:setVisible(showRed)

	if not isRefreshLand then
		self:updateIsLand()
	end
	local tbl = type(params) == 'table' and params or dictToLuaTable(params)
	if not table.isNilOrEmpty(tbl) then
		self:updateBuffLable()
	end
	if tag == tabState.Reward then 
		self:updateTabReward()
	elseif tag == tabState.Explore then 
		self:updateTabExplore()
	elseif tag == tabState.Format then 
		self:updateTabFormat()
	elseif tag == tabState.Renovation then 
		self:updateTabRenovation()
	end
end

function TheHeavensDiscoveryViewV2:onClickFAQ()
	FaqHelper:call("showSingleFAQ", "45336")
end

-- 战斗日志
function TheHeavensDiscoveryViewV2:onClickFightLog()
	cc.UserDefault:getInstance():setBoolForKey("TheHeaven_FightLogRed", false)
	self.ui.m_sprRedPotRz:setVisible(false)
	local view = Drequire("game.TheHeavens.TheHeavensFightLogView"):create()
    PopupViewController:addPopupView(view)
end

function TheHeavensDiscoveryViewV2:openView()
	self.thCtrl:changeTabByIndex(self.selectedPageIdx, 3, self.m_lastInfoData, self)
end

function TheHeavensDiscoveryViewV2:onSwitch(pSender, event)
	local tag = pSender:getTag()
	self.thCtrl:changeTabByIndex(self.selectedPageIdx, tag, self.m_lastInfoData, self)
end

function TheHeavensDiscoveryViewV2:onSwitchToTag3()
	self.m_gotoOpenTag3 = true
end

function TheHeavensDiscoveryViewV2:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function TheHeavensDiscoveryViewV2:onClickGetReward()
	self:setEnabledGray(self.ui.m_btnGetReward, false)
	self.thCtrl:requestGetExporeReward()
end

function TheHeavensDiscoveryViewV2:onClickRefreshPower()
	if self.exploreStatus ~= 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52027201"), 3, 0, true)
		return
	end
	if table.isNilOrEmpty(self.chooseGeneral) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52027213"), 3, 0, true)
		return
	end
	self.ui.m_btnRefreshPower:setEnabled(false)
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_btnRefreshPowerSpr, true)
	self.thCtrl:requestRefreshFormation()	
end

function TheHeavensDiscoveryViewV2:onClickStartExplore()
	if self.exploreLv < 1 then 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52027161"))
		return
	end
	if table.isNilOrEmpty(self.thCtrl.chooseRw) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("175205"), 3, 0, true)
        if not string.isNilOrEmpty(self.chooseRewardGuideId) then
            LuaScriptGuideController:getInstance():push(self.chooseRewardGuideId)
        end
		return
	end
	if table.isNilOrEmpty(self.chooseGeneral) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52027213"), 3, 0, true)
        if not string.isNilOrEmpty(self.chooseHeroGuideId) then
            LuaScriptGuideController:getInstance():push(self.chooseHeroGuideId)
        end
		return
	end

	local hardLevel,hardLevelName = self.thCtrl:getHardLevelByPower(self.fightTotalPower,1,self.landId)
	if hardLevel==nil or not (hardLevel>=4 or not table.isNilOrEmpty(self.exploreRewardData)) then 
		self.thCtrl:requestStartExpore({num=self.exploreNum})
	else
		local view = Drequire("game.TheHeavens.TheHeavensExploreComfirmView"):create(self.exploreNum,self.landId,hardLevel,hardLevelName)
		PopupViewController:addPopupView(view)
	end
end

function TheHeavensDiscoveryViewV2:onClickIslandInfo()
	local view = Drequire("game.TheHeavens.TheHeavensIslandView"):create(1,self.fightTotalPower)
	PopupViewController:addPopupView(view)
end

function TheHeavensDiscoveryViewV2:onClickMonsterInfo()
	local view = Drequire("game.TheHeavens.TheHeavensIslandView"):create(2,self.fightTotalPower)
	PopupViewController:addPopupView(view)
end

function TheHeavensDiscoveryViewV2:onClickChooseIsland()
	self:sendCmdGetData()
	self:openIsLandChooseViewById(self.landId)
end

function TheHeavensDiscoveryViewV2:openIsLandChooseViewById(landId)
	local view = Drequire("game.TheHeavens.TheHeavensIsLandChooseView"):create(landId)
	PopupViewController:addPopupView(view)
end

function TheHeavensDiscoveryViewV2:onClickBuyMonthCard()
	if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
		if CCCommonUtilsForLua:isFunOpenByKey("KPICenter") then
            local param = {index = 2,subIndex = 2}
            require("game.kpiCenter.kpiCenterController").showMainView(param)
        else
            CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
        end
	else
		local view = MonthCardView:call("create")
		PopupViewController:addPopupInView(view)
	end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create("765987"), "id")
end

-- 探索次数减
function TheHeavensDiscoveryViewV2:onReduceClick()
	self.exploreNum = self.exploreNum - 1
	self.exploreNum = math.max(1, self.exploreNum)
	self:setExploreTime()
end

-- 探索次数加
function TheHeavensDiscoveryViewV2:onAddClick()
	self.exploreNum = self.exploreNum + 1
	self.exploreNum = math.min(self.exploreNum, self.exploreMaxCount)
	self:setExploreTime()
end

function TheHeavensDiscoveryViewV2:setExploreTime()
	local buffData = self.thCtrl:getDeviceBuffData()
	local timeBuffPer = atoi(buffData["7"])
	local isLandExploreTime = self.thCtrl:getLandCfgExploreTime(self.landId, self.exploreNum)
	if timeBuffPer>0 then
		isLandExploreTime = isLandExploreTime/(1+timeBuffPer/100)
	end
	local timeStr = CC_SECTOA(math.ceil(isLandExploreTime * 60))
	self.ui.m_lbExploreTime:setString(timeStr)
	self.ui.m_lbExploreNum:setString(self.exploreNum)
end

function TheHeavensDiscoveryViewV2:setEnabledGray(btnNode, enable, exParams)
	btnNode:setEnabled(enable)
	local childTable = btnNode:getChildren()
	for i = 1,#childTable do
		local cnode = childTable[i]
		CCCommonUtilsForLua:call("setSpriteGray", cnode, not enable)
	end
end

function TheHeavensDiscoveryViewV2:updateMonthCardTip()
	local haveCard = self.thCtrl:getWeekCardLeftDay() > 0
	self.ui.m_cardTime:setVisible(haveCard)
	local timeNow = utils.timeNow() * 1000
	local weekCardEndTime = tonumber(self.m_lastInfoData.weekCardEndTime or (timeNow))
	local timeDuration = math.floor((tonumber(weekCardEndTime) - timeNow) / 1000)
	if timeDuration>0 then
		utils.attachCDForLabel( self.ui.m_cardlefttime, timeDuration)
	end
end

function TheHeavensDiscoveryViewV2:updateSelectReward(params)
	local tbl = dictToLuaTable(params)
	if tbl.idx and tbl.config then
		if atoi(tbl.idx) > #self.thCtrl.chooseRw then
			table.insert( self.thCtrl.chooseRw, #self.thCtrl.chooseRw+1, tbl.config )
		else
			self.thCtrl.chooseRw[atoi(tbl.idx)]=tbl.config
		end
		self.thCtrl:requestChooseItem({reward=self.thCtrl.chooseRw})
		self:updateTabReward()
	end
end

function TheHeavensDiscoveryViewV2:updateFormatHero()
	-- 英雄
	local cellClass = Drequire("game.TheHeavens.TheHeavensFormatCell")
	local tempCnt1 = self.chooseHeadNum
	local width = 530 / (tempCnt1+1)
	for k=1, tempCnt1 do
		local v = {}
		v.pos = ccp(-530*0.5 + width*k, 0)
		local headId = (self.chooseGeneral[k] and self.chooseGeneral[k].id) or ""
		v.headId = headId
		v.lockState = k <= self.unlockGeneralNum and 0 or 1  -- 0已解锁; 1未解锁
		v.type = 0

		local tagNum = 2000+k
		local node = self.ui.m_nodeChooseHero:getChildByTag(tagNum)
		if not node then
			node = cellClass:create(v,k,self.chooseGeneral,self.unlockGeneralNum,self)
			node:setPosition(v.pos)
			node:setTag(tagNum)
			self.ui.m_nodeChooseHero:addChild(node)
		else
			node:refreshNode(v,k,self.chooseGeneral,self.unlockGeneralNum,self)
		end
	end
end

function TheHeavensDiscoveryViewV2:updateFormatDragon()
	-- 龙
	local cellClass = Drequire("game.TheHeavens.TheHeavensFormatCell")
	local tempCnt2 = self.chooseDragonNum
	local width = 530 / (tempCnt2+1)
	for k=1, tempCnt2 do
		local v = {}
		v.pos = ccp(-530*0.5 + width*k, 0)
		local dragonId = (self.chooseDragon[k] and self.chooseDragon[k].id) or ""
		v.headId = dragonId
		v.lockState = k <= self.unlockDragonNum and 0 or 1
		v.type = 1

		local tagNum = 3000+k
		local node = self.ui.m_nodeChooseDragon:getChildByTag(tagNum)
		if not node then
			node = cellClass:create(v,k,self.chooseDragon,self.unlockDragonNum,self)
			node:setTag(tagNum)
			node:setPosition(v.pos)
			self.ui.m_nodeChooseDragon:addChild(node)
		else
			node:refreshNode(v,k,self.chooseDragon,self.unlockDragonNum,self)
		end
	end
end

function TheHeavensDiscoveryViewV2:updateBuffLable()
	local cardAddBuff = CCCommonUtilsForLua:call("getStateEffectValueByNum", 5971)
	local buffData = self.thCtrl:getDeviceBuffData()
	local timeBuffPer = atoi(buffData["7"])
	self.rewardBuffPer = atoi(buffData["2"])+cardAddBuff
	local dropRewardBuffPer = atoi(buffData["3"])+cardAddBuff
	local devicePowerNum = atoi(buffData["6"])
	local zlxzPer = atoi(buffData["5"])
	self.fightTotalPower = (self.fightPower+devicePowerNum)*(100+zlxzPer)*0.01
	if self.selectedTab == tabState.Format then
		local buffListData = {
			{isBuffEfc=true,desc1=getLang("52027191"),desc2=CC_CMDITOAL(self.fightTotalPower),numColor="<c ffffffff>"},-- 总战力
			{isBuffEfc=true,desc1=getLang("52691131"),desc2=CC_CMDITOAL(self.fightPower),numColor="<c ffffffff>"},-- 出征战力
			{isBuffEfc=true,desc1=getLang("52691137"),desc2=CC_CMDITOAL(devicePowerNum),numColor="<c ffffffff>"},-- 装置战力
			{isBuffEfc=true,desc1=getLang("52691132"),desc2=zlxzPer.."%"},-- 装置增益
			{isBuffEfc=true,desc1=getLang("52027192"),desc2=string.format("-%s%%",timeBuffPer)},-- 探索时间增益
			{isBuffEfc=true,desc1=getLang("52027193"),desc2=self.rewardBuffPer.."%"},-- 常规奖励增益
			{isBuffEfc=true,desc1=getLang("52027194"),desc2=dropRewardBuffPer.."%"},-- 战斗掉落增益
			-- {isBuffEfc=true,desc1=getLang("52027195"),desc2=0.."%"},-- 精英遭遇时,战力增益
		}
		self.ui:setTableViewDataSource("m_buffTableView", buffListData)
	end
	self:setExploreTime()
end

---------------------------- 探索-岛屿所需预览 end----------------------------
local gridRowNum = 4
function TheHeavensDiscoveryViewV2:gridAtIndex2(tab, idx)
	if (idx >= #self.exploreRewardData) then return end
	local cell = tab:dequeueGrid()
	local data = self.exploreRewardData[idx + 1]
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(data, idx, 65) end
	else
	 	local node = TheHeavensRewardCell:create(data, idx, 65)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

-- 探索所需
function TheHeavensDiscoveryViewV2:createExploreTableView()
	self.ui.m_nodeList:removeAllChildren()
	if not self.m_exploreTableView then
		local listSize = self.ui.m_nodeList:getContentSize()
		local delegate = {
			gridAtIndex = function(tab, idx) return self:gridAtIndex2(tab, idx) end,
			numberOfCellsInTableView = function(tab) return #self.exploreRewardData end,
			numberOfGridsInCell = function (tab) return 1 end,
			gridSizeForTable = function(tab, idx) return 85, 85 end
		}
		self.m_exploreTableView = require("game.utility.TableViewMultiCol").new(listSize)
		self.m_exploreTableView:setDelegate(delegate)
		self.m_exploreTableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
		self.ui.m_nodeList:addChild(self.m_exploreTableView)
	end
	self.m_exploreTableView:reloadData()
end
---------------------------- 探索-岛屿所需预览 end----------------------------

function TheHeavensDiscoveryViewV2:getExporeRewardBack(dict)
	cc.UserDefault:getInstance():setBoolForKey("TheHeaven_FightLogRed", true)
	local tbl = dictToLuaTable(dict)
	if self.sky_city_guide == "0" and (tbl and tbl.sky_city_guide == "1") then
		tbl.isRewardBack = true
		local guideIdx = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_guide_new", "k3")
		if not string.isNilOrEmpty(guideIdx) then
			LuaScriptGuideController:getInstance():push(guideIdx)
		end
	end
	if tbl.forceLandId then
		self:refreshIsLand(dict)
		return
	end
	self:updateView(tbl, true)
end

function TheHeavensDiscoveryViewV2:startExploreBack(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.forceLandId then
		self:refreshIsLand(dict)
		return
	end
	self:updateView(dict)
end

function TheHeavensDiscoveryViewV2:refreshIsLand(dict)
	self.selectedTab = tabState.Explore
	self.playingAni = true
	self:updateView(dict, true)
	self:playAniByName(self.ui.m_exploreRefreshAni,"sk_TheHeavens_kongdaotansuo.atlas","sk_TheHeavens_kongdaotansuo.json","animation",false)
end

function TheHeavensDiscoveryViewV2:updateSelectHeroorDragon(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.type == SOILDERTYPE.DRAGON then
		self.thCtrl:requestChooseDragon({selectedInfoStr=tbl.selectedInfoStr})
	else
		self.thCtrl:requestChooseHero({selectedInfoStr=tbl.selectedInfoStr})
	end
end

function TheHeavensDiscoveryViewV2:updateSelectHeroorDragonBack(dict)
	local tbl = dictToLuaTable(dict)
	if not tbl.infoDic then return end
	self:updateData(tbl)
	local chooseStr = tbl.infoDic.heroInfo or tbl.infoDic.dragonInfo
	local chooseTbl = {}
	if not string.isNilOrEmpty(chooseStr) then
		local chooseStrArr = string.split(chooseStr, "|")
		for k, v in pairs(chooseStrArr) do
			if v then
				local tempTbl = string.split(v, ";")
				table.insert(chooseTbl, {id=tempTbl[2],index=tempTbl[1]})
			end
		end
	end
	if tbl.infoDic.heroInfo then
		self.chooseGeneral = chooseTbl
	elseif tbl.infoDic.dragonInfo then
		self.chooseDragon = chooseTbl
	end
	self:updateFormatHero()
	self:updateFormatDragon()
	self:updateBuffLable()
	self:setArmyIcon(self.ui.m_armyNodeFormat, self.ui.m_armyIconFormat, self.armyType)
end

function TheHeavensDiscoveryViewV2:playAniByName(pNode,atlasName,jsonName,aniName,loopState)
	pNode:removeAllChildren()
	pNode:setVisible(true)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. jsonName
    local atlas = rootPath .. atlasName
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then  
			pNode:addChild(animationObj)
        	animationObj:setAnimation(0, aniName, loopState)  
			self.ui.m_islandSprAni:stopAllActions()
			local landCfg = self.thCtrl:getLandCfgById(self.landId)
			if landCfg and not string.isNilOrEmpty(landCfg.pic) then
				local sf = CCLoadSprite:call("getSF", landCfg.pic..".png")
				if sf then
					self.ui.m_islandSpr:setSpriteFrame(sf)
					self.ui.m_islandSprAni:setSpriteFrame(sf)
					self.ui.m_islandSprAni:setOpacity(0)
					self.ui.m_islandSprAni:setVisible(true)
				end
			end
			self.ui.m_islandSprAni:runAction(cc.FadeIn:create(1.16))
			local function CallBack(event)
				self.playingAni = false
				self:updateIsLand()
				self.ui.m_islandSprAni:setVisible(false)
				pNode:setVisible(false)
			end
			animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
            return animationObj
        end
    end
    return nil
end

function TheHeavensDiscoveryViewV2:onClickGmGuide()
	local view = Drequire("game.VisualStorySystem.ScriptGuideGMView"):create()
	PopupViewController:addPopupView(view)
end

return TheHeavensDiscoveryViewV2
