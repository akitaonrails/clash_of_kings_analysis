
local FestivalActivitiesOnlineRewardCell = class("FestivalActivitiesOnlineRewardCell",
	function ()
		return cc.TableViewCell:create()
	end
)

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local cellSize = 70
FestivalActivitiesOnlineRewardCell.__index = FestivalActivitiesOnlineRewardCell

local ActivityRewardCell = class("ActivityRewardCell", function ()
	return cc.TableViewCell:create()
	end)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesOnlineRewardCell_ui"

function FestivalActivitiesOnlineRewardCell.create()
    local view = FestivalActivitiesOnlineRewardCell.new()
    Drequire(default_ccb_ui):create(view, 1)
    if view:initView() == false then
        return nil
    end
    return view
end

function FestivalActivitiesOnlineRewardCell:initView()
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang("101313"))	
	self.rewardTbl = {}
    local listViewSize = self.ui.m_rewardListNode:getContentSize()
    local function createFunc(index)
        local item = ActivityRewardCell.new()
        return item.new(self.rewardTbl[index+1])
    end

    local function refreshFunc(cell, index)
        cell:refresh(
            self.rewardTbl[index+1]
            )
    end

    local function _numFunc()
        return #self.rewardTbl
    end

    self.m_noteListTableView = require("game.utility.TableViewExt").new({
        size        = listViewSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        numFunc     = _numFunc,
        cellSize    = cc.size(cellSize, cellSize),
    })
    self.ui.m_rewardListNode:addChild(self.m_noteListTableView)

	return true
end

function FestivalActivitiesOnlineRewardCell:refreshCell(info, idx)
    if info == nil then
        return
    end
    dump(info, 'FestivalActivitiesOnlineRewardCell:refreshCell')
    self.data = info
    self.idx = idx
    self.m_leftTime = 0 --领奖剩余时间
    if info.time and idx == 0 then
        self.m_leftTime = info.time/1000 - getTimeStamp() 
    end

    if self.m_leftTime < 0 then
        self.m_leftTime = 0
    end

    self:updateTimeLabel()

    if idx == 0 then --第一条为主任务
        self.ui.m_progressLabel:setVisible(false)
        self.ui.m_rwdBtn:setPositionY(-12);
        CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang("101313")) --领取【按钮叫：已领取】
        if info.totalCan == "1" then --可以领取
            self.ui.m_rwdBtn:setEnabled(true)
        else
            self.ui.m_rwdBtn:setEnabled(false)
        end
    else
        self.ui.m_progressLabel:setVisible(true)
        self.ui.m_rwdBtn:setPositionY(0);
        self.ui.m_progressLabel:setString(self.data.totalCount.."/"..self.data.totalScore)
        if self.data.totalCount >= self.data.totalScore then
            self.ui.m_progressLabel:setColor(cc.c3b(132,233,170))
        else
            self.ui.m_progressLabel:setColor(cc.c3b(255,0,0))
        end
        if info.totalCan == "1" then
            self.ui.m_rwdBtn:setEnabled(false)
            CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang("101312")) --已领取【按钮叫：已领取】
        elseif info.totalCan == "2" then
            self.ui.m_rwdBtn:setEnabled(true)
            CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang("101313"))	--可以领取【按钮叫：领取】
        else
            self.ui.m_rwdBtn:setEnabled(false)
            CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang("101313")) --不能领取【按钮叫：领取】
        end
    end
    
    self.rewardTbl = {}
    self:showRewardData()
end

function FestivalActivitiesOnlineRewardCell:refreshData(ref)
	if nil == ref then 
        dump("FestivalActivitiesOnlineRewardCell:refreshData ref is nil")
        return 
    end
    local rwdId = ref:getCString()

    if rwdId == self.data.totalReward then
    	local rwd = GlobalData:call("getCachedRewardData", rwdId)
        self.data.rwdData = arrayToLuaTable(rwd)
        if self.data.rwdData then
        end
        self:showRewardData()
    end

end

function FestivalActivitiesOnlineRewardCell:showRewardData()
	local info = self.data
    -- 奖励
    local list = {}
    if info.rwdData and #info.rwdData > 0 then
    	list = info.rwdData -- 已获取奖励数据
    elseif info.totalReward then
    	local rwd = GlobalData:call("getCachedRewardData", info.totalReward)
		list = arrayToLuaTable(rwd)
		info.rwdData = list
		if #list == 0 then
			GlobalData:call("checkAndRequestRewardData", info.totalReward)
		end
    end
    self.rewardTbl = list
    --dump(list, "FestivalActivitiesOnlineRewardCell:showRewardData list is: ")

	self.m_noteListTableView:resetListByNumChange(#self.rewardTbl)
end

function FestivalActivitiesOnlineRewardCell:onClickRwdBtn()
    -- Dprint('FestivalActivitiesOnlineRewardCell:onClickRwdBtn process', self.process, self.target)
    if self.idx == 0 then
        if self.data.totalCan == "1" then
            Drequire("game.activity.FiveAnniversary.FiveAnniversaryCmd")("cmdFiveAnniversaryMain", self.idx):send()
        else
            CCCommonUtilsForLua:call("flyText", getLang("E100171"))
        end
    else
        if self.data.totalCan == "2" then
            Drequire("game.activity.FiveAnniversary.FiveAnniversaryCmd")("cmdFiveAnniversarySub", self.idx):send()
        else
            CCCommonUtilsForLua:call("flyText", getLang("E100171"))
        end
    end
end

function FestivalActivitiesOnlineRewardCell:onEnter()
    self:onEnterFrame(0)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
    end, 1, false))
    
    local function onRewardReturn (ref)
        self:refreshData(ref)
    end
    local handler = self:registerHandler(onRewardReturn)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, 'MSG_GET_REWARD_DETAIL_BACK')
end

function FestivalActivitiesOnlineRewardCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
end

function FestivalActivitiesOnlineRewardCell:updateTimeLabel()
    if self.idx == 0 then
        if self.data then
            if tonumber(self.data.currTimes) >= tonumber(self.data.totalScore) then
                self.ui.m_titleLabel:setString(getLang("107517")) --已完成任务
                self.ui.m_rwdBtn:setEnabled(false)
            elseif self.m_leftTime > 0 then
                self.ui.m_rwdBtn:setEnabled(false)
                self.ui.m_titleLabel:setString(getLang("660033", CC_SECTOA(self.m_leftTime), self.data.currTimes, self.data.totalScore))
            else
                self.data.totalCan = "1"
                self.ui.m_rwdBtn:setEnabled(true)
                self.ui.m_titleLabel:setString(getLang("660033", CC_SECTOA(0), self.data.currTimes, self.data.totalScore))
            end
        else
            self.ui.m_rwdBtn:setEnabled(false)
            self.ui.m_titleLabel:setString(getLang("660033", CC_SECTOA(0), self.data.currTimes, self.data.totalScore))
        end
    else
        if self.data then
            self.ui.m_titleLabel:setString(getLang("660034", self.data.totalScore))
            if self.data.totalCan == "2" then
                self.ui.m_rwdBtn:setEnabled(true)
            else
                self.ui.m_rwdBtn:setEnabled(false)
            end
        else
            self.ui.m_titleLabel:setString(getLang("660034", 0))
            self.ui.m_rwdBtn:setEnabled(false)
        end
    end
end

function FestivalActivitiesOnlineRewardCell:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
        self.m_leftTime = self.m_leftTime - 1
    end
	self:updateTimeLabel()
end
-------------------------------------------------------

function ActivityRewardCell:ctor(data)
	Dprint("ActivityRewardCell:ctor")
	
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NewbieTaskReward"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)
    node:setPosition(cc.p(cellSize / 2, cellSize/2))

    self:refresh(data)
end

function ActivityRewardCell:refresh(data)
	if nil == data then
		return
	end
	self.m_iconNode:removeAllChildren()
	self.m_numLabel:setString("")
    self.m_nodeMain:setScale(0.7)
    local t = tonumber(data.type)
	if t == 7 or t == 14 then
		-- 道具 装备
		local value = data.value
	    if nil ~= value then
	    	self.itemId = tostring(value.id)

		    local itemData = {
			    type = 0,
			    itemId = self.itemId,
			    num = value.num
		    }
		    -- local icon_node = CCNode:create()
		    local icon_node = self.m_iconNode
		    local iconSize = 70
		    LibaoCommonFunc.createItemInfoShow(itemData, icon_node, iconSize, nil, nil, nil, true)

		    if nil ~= value.num then
		    	self.m_numLabel:setString(tostring(value.num))
		    	-- self.m_numLabel:setLocalZOrder(icon_node:getLocalZOrder() + 1)
		    end
	    end
	end
end


return FestivalActivitiesOnlineRewardCell
