-- 【周常活动任务单元】
-- 【2018.1.23 awen】

local ActivityWeekCell = class("ActivityWeekCell", 
	function ( )
		return cc.TableViewCell:create()
	end
)

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local cellSize = 90
ActivityWeekCell.__index = ActivityWeekCell

local ActivityRewardCell = class("ActivityRewardCell", function (  )
	return cc.TableViewCell:create()
	end)


function ActivityWeekCell.create(  )
    local view = ActivityWeekCell.new()
    Drequire("game.activity.week.ActivityWeekCell_ui"):create(view, 1)
    if view:initView(  ) == false then
        return nil
    end
    return view
end

function ActivityWeekCell:initView(  )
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

function ActivityWeekCell:refreshCell(info , idx)
    -- dump(info, 'ActivityWeekCell:refreshCell')
    self.data = info

    self.process = tonumber(info.process) or 0
    self.target = tonumber(info.target) or 1
    if self.process>self.target then
    	self.process = self.target
    end
    -- 标题
    if info.name then
    	self.ui.m_titleLabel:setString(getLang(info.name, info.target))
    end

    -- 进度
    self.ui.m_progressLabel:setString(getLang("176035", self.process, self.target))

    self.rewardTbl = {}
    self:showRewardData()
end

function ActivityWeekCell:refreshData(ref)
	if nil == ref then 
        dump("ActivityWeekCell:refreshData ref is nil")
        return 
    end
    local rwdId = ref:getCString()

    if rwdId == self.data.reward then
    	local rwd = GlobalData:call("getCachedRewardData", rwdId)
        self.data.rwdData = arrayToLuaTable(rwd)
        if self.data.rwdData then
        end
        self:showRewardData()
    end

end

function ActivityWeekCell:showRewardData()
	local info = self.data
    -- 奖励
    local list = {}
    if info.rwdData and #info.rwdData > 0 then
    	-- 已获取奖励数据
    	list = info.rwdData
    elseif info.reward then
    	-- Dprint('ActivityWeekCell:refreshCell reward', info.reward)
    	local rwd = GlobalData:call("getCachedRewardData", info.reward)
		list = arrayToLuaTable(rwd)
		info.rwdData = list
		if #list == 0 then
			GlobalData:call("checkAndRequestRewardData", info.reward)
		end
    end
    if #list == 0 and self.data.rwdData then
        list = self.data.rwdData
    end
    self.rewardTbl = list
    -- dump(list, "ActivityWeekCell:showRewardData list is: ")

    -- 按钮
    local isReward = tonumber(info.isreward) or 0

    if isReward > 0 then
		self.ui.m_rwdBtn:setEnabled(false)
		CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang("176038"))		--176038=已领取
	elseif self.process >= self.target then
		self.ui.m_rwdBtn:setEnabled(true)
		CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang("176036")) 	--176036=领取奖励
        self.ui.m_rwdBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","but_blue.png"), CCControlStateNormal)
        self.ui.m_rwdBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","but_blue.png"), CCControlStateHighlighted)
	else
		self.ui.m_rwdBtn:setEnabled(true)
		CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang("176037"))		--176037=前往
        self.ui.m_rwdBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","btn_green3.png"), CCControlStateNormal)
        self.ui.m_rwdBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","btn_green3.png"), CCControlStateHighlighted)
	end
	self.m_noteListTableView:resetListByNumChange(#self.rewardTbl)
end

function ActivityWeekCell:onClickRwdBtn(  )
	-- Dprint('ActivityWeekCell:onClickRwdBtn process', self.process, self.target)
	if self.data then
		if self.process<self.target then	--前往
			Dprint('ActivityWeekCell:onClickRwdBtn go', self.data.gotype, self.data.go)
            --道具获取不关界面
            if atoi(self.data.gotype) ~= 10 then PopupViewController:call("removeAllPopupView") end
			CCCommonUtilsForLua.jumpToTarget(self.data.gotype, self.data.go)
		else 	--领取奖励
			Drequire("game.activity.week.ActivityWeekCmd")("cmdActivityWeekClaim", self.data.id):send()
		end
	end
end

function ActivityWeekCell:onEnter()
	-- registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)
    local function onRewardReturn (ref)
        self:refreshData(ref)
    end
    local handler = self:registerHandler(onRewardReturn)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, 'MSG_GET_REWARD_DETAIL_BACK')
end

function ActivityWeekCell:onExit()
	-- unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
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
		    local iconSize = 80
		    LibaoCommonFunc.createItemInfoShow(itemData, icon_node, iconSize, nil, nil, nil, true)

		    if nil ~= value.num then
		    	self.m_numLabel:setString(tostring(value.num))
		    	-- self.m_numLabel:setLocalZOrder(icon_node:getLocalZOrder() + 1)
		    end
	    end
	end
end


return ActivityWeekCell