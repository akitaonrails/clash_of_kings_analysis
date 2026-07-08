local Utils = Drequire('game.formationTrain.utils.Utils')
local ArmsDrilDailyRewardlView = class("ArmsDrilDailyRewardlView", PopupBaseView)

function ArmsDrilDailyRewardlView:create(baseView) 
    local view = ArmsDrilDailyRewardlView.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrilDailyRewardlView_ui"):create(view, 1)
    if view:initView(baseView) == false then
        return nil
    end
    return view
end

function ArmsDrilDailyRewardlView:initView(baseView)
    self.m_baseView = baseView
    self.ctrl = require("game.anniversary11.ArmsDrill.ArmsDrillController").getInstance()
    self.m_data = self.ctrl.m_activityData

    self.ui.m_titleLabel:setString(getLang("53119844"))
    self.ui.m_lbTitle2:setString(getLang("52666704"))
    self.ui.m_lbDes:setString(getLang("53119845", self.m_data.needPoints))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn1Cell, getLang("101313"))
    self.ui.m_buyBtn1Cell:setEnabled(not self.ctrl:isReceiveTodyAward())
    if not self.ctrl:isReceiveTodyAward() then
        self.ui.m_buyBtn1Cell:setEnabled(tonumber(self.m_data.todayPoints) >= tonumber(self.m_data.needPoints))
    end
    self:setButtonStr(self.ctrl:isReceiveTodyAward())

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    self.rewardId = self.m_data.dailyRewardId
    local reward = GlobalData:call("getCachedRewardData", self.rewardId)
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                local rewardData = arrayToLuaTable(reward)
		        if not table.isNilOrEmpty(rewardData) then
                    self:setTableView(rewardData)
                end
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rewardData = arrayToLuaTable(reward)
		if not table.isNilOrEmpty(rewardData) then
            self:setTableView(rewardData)
        end
    end
    return true
end

function ArmsDrilDailyRewardlView:setTableView(rewardData)
    self.m_rewardData = rewardData
    if not self.m_tableView then
		self.m_tableView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})
	end
    self.m_tableView:reloadData()
end

function ArmsDrilDailyRewardlView:setButtonStr(isReceive)
    if isReceive then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn1Cell, getLang("101312"))
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn1Cell, getLang("101313"))
    end
end

function ArmsDrilDailyRewardlView:onEnter()
    registerScriptObserver(self, self.reqAllianceSupportCallback, "ArmsDrillController_reqGetDailyReward_callback")
end

function ArmsDrilDailyRewardlView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "ArmsDrillController_reqGetDailyReward_callback")
end

function ArmsDrilDailyRewardlView:reqAllianceSupportCallback()
    self.m_data = self.ctrl.m_activityData
    self.ui.m_buyBtn1Cell:setEnabled(not self.ctrl:isReceiveTodyAward())
    self:setButtonStr(self.ctrl:isReceiveTodyAward())
    if self.m_baseView then
        self.m_baseView:setTodyBtnGray(true)
    end
end

function ArmsDrilDailyRewardlView:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function ArmsDrilDailyRewardlView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onCloseBtnClick()
end

function ArmsDrilDailyRewardlView:onCloseBtnClick(  )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:call("closeSelf")
end

function ArmsDrilDailyRewardlView:onBuyClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ctrl:reqGetDailyReward()
end

function ArmsDrilDailyRewardlView:gridAtIndex(tab, idx)
	local dataIdx = idx+1
	if dataIdx > #self.m_rewardData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
		cell:refreshCell(self.m_rewardData[dataIdx])
		cell:setAnchorPoint(ccp(0.5, 0.5))
    else
        cell:refreshCell(self.m_rewardData[dataIdx])
	end
	return cell
end

function ArmsDrilDailyRewardlView:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_rewardData/6)
end

function ArmsDrilDailyRewardlView:numberOfGridsInCell(tab)
	return 6
end

function ArmsDrilDailyRewardlView:gridSizeForTable(tab, idx)
	return 85, 110
end

return ArmsDrilDailyRewardlView