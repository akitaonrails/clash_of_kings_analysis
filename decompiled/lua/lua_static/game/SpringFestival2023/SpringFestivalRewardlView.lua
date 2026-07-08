local Utils = Drequire('game.formationTrain.utils.Utils')
local SpringFestivalRewardlView = class("SpringFestivalRewardlView", PopupBaseView)
function SpringFestivalRewardlView:create() 
    local view = SpringFestivalRewardlView.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrilDailyRewardlView_ui"):create(view, 1)
    if view:initView() == false then
        return nil
    end
    return view
end

function SpringFestivalRewardlView:initView()
    self.ctrl = require("game.SpringFestival2023.SpringFestival2023Ctl").getInstance()
    self.m_data = self.ctrl:getData()

    self.ui.m_titleLabel:setString(getLang("53119844"))
    self.ui.m_lbTitle2:setString(getLang("52666704"))
    self.ui.m_lbDes:setString(getLang("53119845", self.m_data.dailyTargetScore))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn1Cell, getLang("101313"))

    local status = self.m_data.dailyRewardState == "1" and true or false
    self.ui.m_buyBtn1Cell:setEnabled(not status)
    if not status then
        self.ui.m_buyBtn1Cell:setEnabled(tonumber(self.m_data.dailyScore) >= tonumber(self.m_data.dailyTargetScore))
    end
    self:setButtonStr(status)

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

    self.rewardId = self.m_data.daily_rewardId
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

function SpringFestivalRewardlView:setTableView(rewardData)
    self.m_rewardData = rewardData
    if not self.m_tableView then
		self.m_tableView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})
	end
    self.m_tableView:reloadData()
end

function SpringFestivalRewardlView:setButtonStr(isReceive)
    if isReceive then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn1Cell, getLang("101312"))
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn1Cell, getLang("101313"))
    end
end

function SpringFestivalRewardlView:onEnter()
    -- registerScriptObserver(self, self.refreshUI, "msg_SpringFestival2023_refresh")
end

function SpringFestivalRewardlView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    -- CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_SpringFestival2023_refresh")
end

function SpringFestivalRewardlView:refreshUI()
    self.m_data = self.ctrl:getData()
    local status = self.m_data.dailyRewardState == "1" and true or false
    self.ui.m_buyBtn1Cell:setEnabled(not status)
    self:setButtonStr(status)
end

function SpringFestivalRewardlView:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function SpringFestivalRewardlView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onCloseBtnClick()
end

function SpringFestivalRewardlView:onCloseBtnClick(  )
	self:call("closeSelf")
end

function SpringFestivalRewardlView:onBuyClick()
    local callBack = function( ) 
		self:refreshUI()
	end
    self.ctrl:reqDailyReward(callBack)
end

function SpringFestivalRewardlView:gridAtIndex(tab, idx)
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

function SpringFestivalRewardlView:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_rewardData/6)
end

function SpringFestivalRewardlView:numberOfGridsInCell(tab)
	return 6
end

function SpringFestivalRewardlView:gridSizeForTable(tab, idx)
	return 85, 110
end

return SpringFestivalRewardlView