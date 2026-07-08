--[[
	龙塔扫荡结果界面
	2019.7.18	Awen
]]

local DragonTowerSweepResult = class("DragonTowerSweepResult", function() return PopupBaseView:create() end)
DragonTowerSweepResult.__index = DragonTowerSweepResult
local EFFECT_VALUE_DRAGON_TOWER = 6000 --付费用：龙塔试炼（含扫荡）奖励提高
------------------------------------------ DragonTowerSweepResult Start --------------------------------------------
function DragonTowerSweepResult.create( dict )
	local view = DragonTowerSweepResult.new()
	Drequire("game.NewDragon.DragonTowerSweepResult_ui"):create(view, 5)
	if view:initView( dict ) then
		return view
	end
end

function DragonTowerSweepResult:initView( dict )
	if dict == nil then return end
    registerTouchHandler(self)
	self:setTouchEnabled(true)
	
	self.v_data = dictToLuaTable(dict)
	-- dump(self.v_data, 'DragonTowerSweepResult:initView')

    if self.v_data == nil or self.v_data.layers == nil then
        return false
    end

    if CCCommonUtilsForLua:isFunOpenByKey("status_card") then
		self.ui.m_statusCard:setVisible(true);
		local effctValue = CCCommonUtilsForLua:call("getEffectValueByNum", EFFECT_VALUE_DRAGON_TOWER)
		if nil and  (effctValue > 0) then
			self.ui.m_statusCardYes:setVisible(true);
			self.ui.m_statusCardNo:setVisible(false);
			-- 301143=特权周卡生效中，龙塔获得奖励提高{0}%
			self.ui.m_statusCardYesTips:setString(_lang_1("301143", tostring(effctValue)));
		else
			self.ui.m_statusCardYes:setVisible(false);
			self.ui.m_statusCardNo:setVisible(true);
		end
	else
		self.ui.m_statusCard:setVisible(false);
	end

	table.insert(self.v_data.layers, {last=1})
	self:startShowRewards()

    return true
end

function DragonTowerSweepResult.create2( data,cityAssist )
	local view = DragonTowerSweepResult.new()
	Drequire("game.NewDragon.DragonTowerSweepResult_ui"):create(view, 5)
	if view:initView2( data,cityAssist ) then
		return view
	end
end

function DragonTowerSweepResult:initView2( data,cityAssist )
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.v_data = data
	-- dump(self.v_data, 'DragonTowerSweepResult:initView2')
    if self.v_data == nil or self.v_data.layers == nil then
        return false
    end
    self.v_cityAssist = cityAssist

    self.ui.m_nodeBottom:setVisible(false)

	table.insert(self.v_data.layers, {last=1})
	self:startShowRewards()

    return true
end


function DragonTowerSweepResult:removeSchedule1( )
    if self.entryId1 then
        self:getScheduler():unscheduleScriptEntry(self.entryId1)
    end
    self.entryId1 = nil
end

function DragonTowerSweepResult:removeSchedule2( )
    if self.entryId2 then
        self:getScheduler():unscheduleScriptEntry(self.entryId2)
    end
    self.entryId2 = nil
end

function DragonTowerSweepResult:addRewardsInTableView( count )
	local tblRewards = self.v_data.layers
    local curTableRewards = {}
    for k=1, count do 
        if k <= #tblRewards then 
            curTableRewards[#curTableRewards+1] = tblRewards[k]
        end
    end
    self.ui:setTableViewDataSource("m_tableView", curTableRewards)
end

function DragonTowerSweepResult:startShowRewards()
    self.currentRewardCount = nil
    self:removeSchedule1()
    self:removeSchedule2()
    function autoMove2Bottom( dt )
        local curOffset = self.ui.m_tableView:getContentOffset()
        if curOffset.y >= 0 then 
            self:removeSchedule2()
            if self.v_cityAssist then
                self:onClickBtnBack()
            end
            return 
        end
        curOffset.y = curOffset.y + 30
        self.ui.m_tableView:setContentOffset(curOffset)
    end

    function updateRewardsTableView( dt )
        local tblRewards = self.v_data.layers
        if not tblRewards or #tblRewards == 0 then
            return
        end
        local totalRewarsCount = #tblRewards
        self.currentRewardCount = self.currentRewardCount+1
        if self.currentRewardCount < 5 then 
            self:addRewardsInTableView(self.currentRewardCount)
        else
            if not self.entryId2 then
				self:removeSchedule1()
				self.currentRewardCount = totalRewarsCount
                self:addRewardsInTableView(totalRewarsCount)
                self.entryId2 = tonumber(self:getScheduler():scheduleScriptFunc(autoMove2Bottom, 0, false)) 
            end 
        end     
    end

	self.currentRewardCount = 0
	updateRewardsTableView(0)
	self.entryId1 = tonumber(self:getScheduler():scheduleScriptFunc(updateRewardsTableView, 0.5, false))
end

function DragonTowerSweepResult:cellSizeForTable(tab, idx)
    local width = 640
	local height = 44

    local first = self.v_data.layers[idx + 1].first or {}
    local awards = self.v_data.layers[idx + 1].awards or {}
    
	if #first > 0 then
        height = height + 30 + math.ceil(#first  / 7)  * 85
    end

    if #awards > 0 then
        height = height + 30 + math.ceil(#awards  / 7)  * 85
    end

    return width, height
end

-- 点击购买
function DragonTowerSweepResult:onClickBtnBuy()
	local _total = #self.v_data.layers
	if self.currentRewardCount ~= _total then
		self:addRewardsInTableView(_total)
	end
	MonthCardController.getInstance():monthCardOrders("MonthCardView")
end

-- 点击确定
function DragonTowerSweepResult:onClickBtnOk(  )
	PopupViewController:call("goBackPopupView")
end

-- 点击返回
function DragonTowerSweepResult:onClickBtnBack()
    PopupViewController:call("goBackPopupView")

    if self.v_cityAssist then
        CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
    end
end

function DragonTowerSweepResult:onEnter(  )
	Dprint("DragonTowerSweepResult:onEnter")
    self.ui.m_labelTitle:setString(getLang("169090"))	--169090=扫荡奖励
    
	-- registerScriptObserver(self, self.refresh, "DragonTowerSweepResult.refresh")
end

function DragonTowerSweepResult:onExit()
	self:removeSchedule1()
    self:removeSchedule2()
	-- unregisterScriptObserver(self, "DragonTowerSweepResult.refresh")
end

function DragonTowerSweepResult:onTouchBegan(x, y)
	return true
end

function DragonTowerSweepResult:onTouchMoved(x, y)
end

function DragonTowerSweepResult:onTouchEnded(x, y)
	if touchInside(self.ui.m_tableView, x, y) then 
        self:removeSchedule2()
    end
end

return DragonTowerSweepResult
