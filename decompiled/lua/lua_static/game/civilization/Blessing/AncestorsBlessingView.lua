-- 先祖赐福界面
local AncestorsBlessingView = class("AncestorsBlessingView",
	function()
		return PopupBaseView:create()
	end
)

AncestorsBlessingView.__index = AncestorsBlessingView

local tubTitleArr = {
	"623071",
	"623072",
	"623073"
}

function AncestorsBlessingView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
	local view = AncestorsBlessingView.new()
	Drequire("game.civilization.Blessing.AncestorsBlessingView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function AncestorsBlessingView:initView()
	if FunOpenController:isUnlock("fun_ancestralBless", true) == false then
		return false
	end
	self.abCtrl = require("game.civilization.Blessing.AncestorsBlessingController").getInstance()
	self.m_tab = 1
	self.ui.m_listTableView._saveOriginOffset = true
	self.m_allRwdNum = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config","bp_receive_config","k1"))
	self:sendCmdGetData()
	return true
end

function AncestorsBlessingView:sendCmdGetData()
	self.tempTab = self.m_tab
	self.m_tab = 0
	self.isFunOn = CCCommonUtilsForLua:isFunOpenByKey("civi_scien_mission_new1")
	self.abCtrl:requestBlessingData()
end

function AncestorsBlessingView:delayRefreshView()
	local function callback()
		self:sendCmdGetData()
	end
	performWithDelay(self, callback, 1.0)
end

function AncestorsBlessingView:onBtnLeft()
	self.ui.m_listTableView._saveOriginOffset = false
	self:setViewByTab(1)
	self.ui.m_listTableView._saveOriginOffset = true
end

function AncestorsBlessingView:onBtnCenter()
	self.ui.m_listTableView._saveOriginOffset = false
	self:setViewByTab(2)
	self.ui.m_listTableView._saveOriginOffset = true
end

function AncestorsBlessingView:onBtnRight()
	self.ui.m_listTableView._saveOriginOffset = false
	self:setViewByTab(3)
	self.ui.m_listTableView._saveOriginOffset = true
end

function AncestorsBlessingView:onClickInfo()
	local params = {}
	params.title = getLang("140072")
    params.info = getLang("623074") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function AncestorsBlessingView:setRedPotView()
	for i=1, 3 do
		local dotNum = 0
		local data = self.m_sourceData["tab" .. i]
		local giftData = self.m_giftData["tab" .. i]
		local isHighUnlock = giftData[1].isPayed ~= "0"  
		local isSuperUnlock = giftData[2].isPayed ~= "0"  
		for k, v in pairs(data) do
			if v.status == "1" then
				dotNum = dotNum + 1
			end
			if v.status ~= "0" then
				if v.status2 ~= "2" and isHighUnlock == true then
					dotNum = dotNum + 1
				end
				if v.status3 ~= "2" and isSuperUnlock == true then
					dotNum = dotNum + 1
				end
			end
		end
		self.ui["m_nodeRedPot" .. i]:setVisible(dotNum ~= 0)
		self.ui["m_lblRedPot" .. i]:setString(tostring(dotNum))
	end
end

function AncestorsBlessingView:setViewByTab(tab)
	if self.m_tab == tab then
		return
	end
	
	self.m_tab = tab
	self.ui.m_btnLeft:setEnabled(self.m_tab ~= 1)
	self.ui.m_btnCenter:setEnabled(self.m_tab ~= 2)
	self.ui.m_btnRight:setEnabled(self.m_tab ~= 3)
	local subTitleArr = self.abCtrl:getSubTabNameArr(self.m_tab)
	for i=1, 3 do
		self.ui["m_lblRewardDes" .. i]:setString(getLang(subTitleArr[i]))
	end
	self.abCtrl.m_curTab = self.m_tab
	local sourceData = self.m_sourceData["tab" .. self.m_tab]
	local giftData = self.m_giftData["tab" .. self.m_tab]
	self.abCtrl.isHighUnlock = giftData[1].isPayed ~= "0"             --高级奖励解锁
    self.abCtrl.isSuperUnlock = giftData[2].isPayed ~= "0"    --史诗奖励解锁
    
    self.abCtrl.highExchangeId = giftData[1].exchangeId or ""          --高级奖励礼包Id
	self.abCtrl.superExchangeId = giftData[2].exchangeId or ""    --史诗奖励礼包Id

	self:setTaskFinStatus(sourceData)
	self:setRedPotView()

	local dayConfig = {1, 0, -1}
	for k=1, #sourceData do
		sourceData[k].day = dayConfig[self.m_tab]
		-- if sourceData[k].status == "2" 
		-- and sourceData[k].status2 == "2" 
		-- and sourceData[k].status3 == "2" then
		-- 	sourceData[k].isGet = 1
		-- else
		-- 	sourceData[k].isGet = 0
		-- end

		sourceData[k].isNew = CCCommonUtilsForLua:call("getPropByIdGroup", "civi_scien_mission", tostring(sourceData[k].missionId), "isNew") == "1" and 1 or 0
		sourceData[k].order = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "civi_scien_mission", tostring(sourceData[k].missionId), "order"))
		sourceData[k].tab = self.m_tab

		local rd1CanGet = sourceData[k].status == "1" 
		local rd2CanGet = sourceData[k].status ~= "0" and sourceData[k].status2 ~= "2" and self.abCtrl.isHighUnlock == true
    	local rd3CanGet = sourceData[k].status ~= "0" and sourceData[k].status3 ~= "2" and self.abCtrl.isSuperUnlock == true
		
		sourceData[k].complete = (sourceData[k].status ~= "0") and 1 or 0

		if rd1CanGet or rd2CanGet or rd3CanGet then
			sourceData[k].canGet = 1
		else
			sourceData[k].canGet = 0
		end
	end

	--可领奖>>未完成>>已完成>>order>>任务ID
	table.sort(sourceData,function ( a,b )
		if a.canGet == b.canGet then 
			if a.complete == b.complete then
				if a.order == b.order then 
					return tonumber(a.missionId) < tonumber(b.missionId)
				else
					return a.order < b.order
				end
			else
				return a.complete < b.complete
			end
		else
			return b.canGet < a.canGet
		end
	end)

	self.missionIds = {}
	for k=1, #sourceData do
		local canGet = sourceData[k].canGet
		if k > self.m_allRwdNum then 
			break 
		else 
			if canGet == 1 then 
				self.missionIds[k] = tostring(sourceData[k].missionId)
			end
		end
	end

	-- if self.ui.m_listTableView and self.offset ~= nil then
	-- 	self.offset = self.ui.m_listTableView:getContentOffset()
	-- end

	self.ui:setTableViewDataSource("m_listTableView", sourceData)
    
	-- if self.offset then
	-- 	self.ui.m_listTableView:setContentOffset(self.offset)
	-- else
	-- 	self.offset = self.ui.m_listTableView:getContentOffset()
	-- end

	self.ui.m_btnCheckReward:setVisible(self.isFunOn)
	self.ui.m_nodeCost:setVisible(self.isFunOn)
	self.ui.m_nodeFindReward:setVisible(self.isFunOn and self.m_tab == 1)
	self.ui.m_lblDes:setVisible((self.isFunOn and self.m_tab ~= 1) or not self.isFunOn)
	self.ui.m_btnAllRwd:setVisible(self.isFunOn and #self.missionIds > 0)
	self:setTipsDesByTab()
end

function AncestorsBlessingView:setTipsDesByTab()
	if not self.isFunOn then return end
	self.ui.m_nodeTipsAdd:removeAllChildren()
	self.ui.m_lblCost:setVisible(self.m_tab ~= 3)
	if self.m_tab == 1 then 
		self.ui.m_lblCost:setString(getLang("624946", CC_CMDITOA(atoi(self.dailyNum))))
	elseif self.m_tab == 2 then
		self.ui.m_lblCost:setString(getLang("624947", CC_CMDITOA(atoi(self.activityNum))))
	else
		self:addTipsLabel()
	end
end

function AncestorsBlessingView:addTipsLabel()
	local x, y = 0, 0
    local anchor = ccp(0.5, 0.5)
    local hyperText = "<s 20><c 84e9aaff><h " .. getLang("624948") .. "@1>"
	local pLabel = IFHyperlinkText:call("create", hyperText, cc.size(250,0), true)
    pLabel:setAnchorPoint(anchor)
    pLabel:setPosition(x, y)
	self.ui.m_nodeTipsAdd:addChild(pLabel)
	
	local function onRegisterHyper() 
		local view = Drequire("game.civilization.Blessing.AncestorsBlessingAchievementView"):create(self.m_sourceData.tab3)
		PopupViewController:addPopupView(view)
	end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
end

function AncestorsBlessingView:refreshData(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "AncestorsBlessingView:refreshData", 10)
	self:analysisData(tbl)
	self:setViewByTab(self.tempTab)
	if self.tempTab == 1 then
		self.abCtrl:setReturnData(tbl)
	end
end

function AncestorsBlessingView:analysisData(tbl)
	self.m_sourceData = {tab1={}, tab2={}, tab3= {}}
	self.m_giftData = {tab1={}, tab2={}, tab3= {}}
	self.m_sourceData.tab1 = tbl.dailyMission or {}
	self.m_sourceData.tab2 = tbl.activityMission or {}
	self.m_sourceData.tab3 = tbl.achieveMission or {}
	self.m_giftData.tab1 = tbl.dailyUnlock or {}
	self.m_giftData.tab2 = tbl.activityUnlock or {}
	self.m_giftData.tab3 = tbl.achieveUnlock or {}
	self.endTime = tonumber(tbl.endTime) or 0
	self.dailyNum = atoi(tbl.dailyNum)
	self.activityNum = atoi(tbl.activityNum)
end

function AncestorsBlessingView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.refreshData, "MsgAncestorsBlessingInfoCommand")
	registerScriptObserver(self, self.delayRefreshView, "MsgAncestorsBlessingGetRewardCommand")
	registerScriptObserver(self, self.delayRefreshView, "MsgAncestorsBlessingGetPayRewardCommand")
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end      
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)) 
end

function AncestorsBlessingView:onExit()
	unregisterScriptObserver(self, "MsgAncestorsBlessingInfoCommand")
	unregisterScriptObserver(self, "MsgAncestorsBlessingGetRewardCommand")
	unregisterScriptObserver(self, "MsgAncestorsBlessingGetPayRewardCommand")
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function AncestorsBlessingView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function AncestorsBlessingView:updateTime(dt)
	local now = WorldController:call("getInstance"):call("getTime")
    if self.endTime and self.endTime >= 0 and self.endTime > now then
        local leftTime = self.endTime/1000 - now/1000
		self.ui.m_lblTime:setString(getLang("623057") .. CC_SECTOA(leftTime))
		self.abCtrl.isActOutTime = false
	else
		-- self:sendCmdGetData()
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
		end
		self.abCtrl.isActOutTime = true
    end
end

function AncestorsBlessingView:onClickBtnFindReward()
	local view = Drequire("game.civilization.Blessing.AncestorsBlessingGetHistoryRewardView"):create()
	PopupViewController:addPopupView(view)
end

function AncestorsBlessingView:onClickBtnCheckReward()
	local rwdData = self:getRewardTbl()
	local title = tubTitleArr[self.m_tab]

	local view = Drequire("game.civilization.Blessing.AncestorsBlessingRewardPreView"):create(rwdData, title)
	PopupViewController:addPopupView(view)
end

function AncestorsBlessingView:getRewardTbl()
	local sourceData = self.m_sourceData["tab" .. self.m_tab]
	local subTitleArr = self.abCtrl:getSubTabNameArr(self.m_tab)
	local tempData = {{title=subTitleArr[1], data={}},
					{title=subTitleArr[2], data={}},
					{title=subTitleArr[3], data={}}}
	for k=1, #sourceData do
		local v = sourceData[k]
		self.abCtrl:mergeReward(tempData[1].data, v.rewardArray)
		self.abCtrl:mergeReward(tempData[2].data, v.rewardArray2)
		self.abCtrl:mergeReward(tempData[3].data, v.rewardArray3)
	end
	return tempData
end

function AncestorsBlessingView:setTaskFinStatus(sourceData)
	self.abCtrl.highRewardIsGet = false     
    self.abCtrl.superRewardIsGet = false     
	if self.m_tab == 3 then -- 只判断成就奖励
		local get2 = true
		local get3 = true
		for k, v in ipairs (sourceData) do
			get2 = get2 and v.status2 == "2" 
			get3 = get3 and v.status3 == "2"   
		end

		self.abCtrl.highRewardIsGet = get2     
		self.abCtrl.superRewardIsGet = get3   
	end
end

function AncestorsBlessingView:onClickAllReward()
	local lenNum = #self.missionIds
	if lenNum == 0 then return end
	local missionIdsStr = table.concat(self.missionIds, ";", 1, lenNum) or ""
	if missionIdsStr ~= "" then
    	self.abCtrl:reqBlessingAllReward(missionIdsStr, "civi_scien_mission")
	end
end

return AncestorsBlessingView
