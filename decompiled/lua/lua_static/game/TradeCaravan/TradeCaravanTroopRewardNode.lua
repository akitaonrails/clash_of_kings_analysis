local Utils = Drequire('game.formationTrain.utils.Utils')

local TradeCaravanTroopRewardNode = class("TradeCaravanTroopRewardNode", function()
    return cc.Node:create()
end)

function TradeCaravanTroopRewardNode:create(data)
	local view = TradeCaravanTroopRewardNode.new()
    Drequire("game.TradeCaravan.TradeCaravanTroopRewardNode_ui"):create(view)
    view:initView(data)
	return view
end

function TradeCaravanTroopRewardNode:ctor()
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()
    self.m_gridCellSize = cc.size(108, 112)
    self.m_tableCellSize = cc.size(120, 100)
    self.m_cellCount = 5
end

function TradeCaravanTroopRewardNode:initView(data)
    self.m_parentData = data
end

function TradeCaravanTroopRewardNode:onEnter()
    registerScriptObserver(self, self.getRewardDetailBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function TradeCaravanTroopRewardNode:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function TradeCaravanTroopRewardNode:clearRewardArray()
    self.m_rewardArray = nil
    self.m_isReqReward = false
end

function TradeCaravanTroopRewardNode:getRewardDetailBack()
    if self.m_rewardArray then
        return
    end
    if not self.m_data then
        return
    end
    self:setRewardData(self.m_data)
end

function TradeCaravanTroopRewardNode:setNodeContentSize(size, isGrid, sizeData)
    if sizeData then
        self.m_sizeData = sizeData
        if isGrid then
            self.m_gridCellSize = cc.size(sizeData.width, sizeData.height)
        else
            self.m_tableCellSize = cc.size(sizeData.width, sizeData.height)
        end
    end
    self:setContentSize(size)
    self.ui.m_nodeGrid:setContentSize(size)
    if isGrid then
        self.m_gridView = Utils.createMultiColTableView({parent = self.ui.m_nodeGrid, owner = self})
    else
        self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeGrid, owner = self, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})
    end
end

function TradeCaravanTroopRewardNode:setRewardData(data)
    self.m_data = data
    local temp_map = {}
    local rewardArr = {}
    for i=1,3 do
        local reward = data["reward" .. i] or data["rewardId" .. i]
        if reward and reward ~= "" then
            local rwd = GlobalData:call("getCachedRewardData", reward)
            local rwdData = arrayToLuaTable(rwd)
            if #rwdData == 0 then
                table.insert(rewardArr, reward)
            else
                temp_map[i] = rwdData
            end
        end
    end
    if #rewardArr > 0 then
        if not self.m_isReqReward then
            GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
            self.m_isReqReward = true
        end
        return
    end

    if not data.interceptedTimes then
        data.interceptedTimes = 0
    end
    if not data.robbedGridIdx then
        data.robbedGridIdx = ""
    end
    local temp_array = string.split(data.robbedGridIdx, ";")
    local rob_map = {}
    for index, value in ipairs(temp_array) do
        rob_map[atoi(value)] = true
    end
    self.m_rewardArray = {}
    local otherArray = {}
    for i=1,3 do
        local array = temp_map[i]
        if array then
            for index, value in ipairs(array) do
                local item = {
                    item = clone(value),
                    num = atoi(value.value.num)
                }
                if i == 2 then
                    local total = atoi(value.value.num)
                    item.num = total - total * self.m_ctrl:getRobRatio() * (data.interceptedTimes)
                elseif i == 3 then
                    if rob_map[index] then
                        item.num = 0
                    end
                end
                if item.num == 0 then
                    table.insert(otherArray, item)
                else
                    table.insert(self.m_rewardArray, item)
                end
            end
        end
    end

    for index, value in ipairs(otherArray) do
        table.insert(self.m_rewardArray, value)
    end

    self:reloadData()

    if self.m_parentData and self.m_parentData.callBack then
        self.m_parentData.callBack(temp_map)
    end
end

function TradeCaravanTroopRewardNode:reloadData()
    if self.m_gridView then
        self.m_gridView:reloadData()
    elseif self.m_tableView then
        self.m_tableView:reloadData()
    end
end

function TradeCaravanTroopRewardNode:gridAtIndex(tab, idx)
	local dataIdx = idx+1
	if dataIdx > #self.m_rewardArray then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire("game.TradeCaravan.TradeCaravanRewardCell"):create()
	end
    cell:refreshCell(self.m_rewardArray[dataIdx], idx, self.m_sizeData)
	return cell
end

function TradeCaravanTroopRewardNode:numberOfCellsInTableView(tab)
    if not self.m_rewardArray then
        return 0
    end
    if self.m_gridView then
        return math.ceil(#self.m_rewardArray / self.m_cellCount)
    else
        return #self.m_rewardArray
    end
end

function TradeCaravanTroopRewardNode:numberOfGridsInCell(tab)
    local size = self:getContentSize()
    self.m_cellCount = math.floor(size.width / self.m_gridCellSize.width)
	return self.m_cellCount
end

function TradeCaravanTroopRewardNode:gridSizeForTable(tab, idx)
	return self.m_gridCellSize.width, self.m_gridCellSize.height
end

function TradeCaravanTroopRewardNode:tableCellAtIndex(tab, idx)
    local dataIdx = idx+1
	if dataIdx > #self.m_rewardArray then
		return
	end
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire("game.TradeCaravan.TradeCaravanRewardCell"):create()
	end
    cell:refreshCell(self.m_rewardArray[dataIdx], idx, self.m_sizeData)
	return cell
end

function TradeCaravanTroopRewardNode:cellSizeForTable(tab, idx)
    return self.m_tableCellSize.width, self.m_tableCellSize.height
end

return TradeCaravanTroopRewardNode