local reward_cell_width = 90

local GreenServerNewPlayerLoginBp2026Cell = class("GreenServerNewPlayerLoginBp2026Cell", function()
    return cc.Layer:create()
end)

function GreenServerNewPlayerLoginBp2026Cell:create()
    CCLoadSprite:call("loadDynamicResourceByName", "RamadanTheme2024_face")
	local view = GreenServerNewPlayerLoginBp2026Cell.new()
    Drequire("game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026Cell_ui"):create(view)
    view:initView()
	return view
end

function GreenServerNewPlayerLoginBp2026Cell:ctor()
    
end

function GreenServerNewPlayerLoginBp2026Cell:onEnter()
    registerScriptObserver(self, self.refreshRewardCallback, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function GreenServerNewPlayerLoginBp2026Cell:initView()
    self.ctrl = require("game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026Controller").getInstance()
end

function GreenServerNewPlayerLoginBp2026Cell:onExit()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function GreenServerNewPlayerLoginBp2026Cell:refreshRewardCallback()
    self:refreshReward(self.m_info)
end

function GreenServerNewPlayerLoginBp2026Cell:refreshReward(info)
    if not info then
        return
    end
    local array = {info.reward, info.payReward}
    local rewardArr = {}
    local rewardData = {}
    for k, v in ipairs(array) do
        local rwd = GlobalData:call("getCachedRewardData", v)
        local rwdData = arrayToLuaTable(rwd)
        if #rwdData == 0 then
            table.insert(rewardArr, v)
        else
            rewardData[k] = rwdData
        end
    end
    self.m_rewardIds = array
    if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)   
    end
    for i=1,2 do
        if rewardData[i] then
            self:setFreeReward(rewardData[i], i)
            self:resetTableView(i, rewardData[i])
        end
    end
end

function GreenServerNewPlayerLoginBp2026Cell:setFreeReward(array, index)
    for i, value in ipairs(array) do
        value["group"] = self.m_info.data[index].group
		value["unlock"] = self.m_info.data[index].unlock
		value["view"] = self
		value["receives"] = tonumber(self.m_info.data[index].receives)
    end
end

function GreenServerNewPlayerLoginBp2026Cell:refreshCell(info, index)
    self.m_info = info
    self.m_index = index + 1
    self.ui.m_lbLevel:setString(info.stage)
    self.ui.m_sprProgress1:setVisible(self.m_index <= tonumber(self.ctrl.m_activityData.day))
    self.ui.m_sprProgress2:setVisible(self.m_index < tonumber(self.ctrl.m_activityData.day))
    if self.m_index == tonumber(self.ctrl.m_activityData.day) then
        self.ui.m_sprPointsOpen:setSpriteFrame(CCLoadSprite:call("loadResource", "FestivalSignIn_current.png"))
    elseif self.m_index > tonumber(self.ctrl.m_activityData.day) then
        self.ui.m_sprPointsOpen:setSpriteFrame(CCLoadSprite:call("loadResource", "FestivalSignIn_lock.png"))
    else
        self.ui.m_sprPointsOpen:setSpriteFrame(CCLoadSprite:call("loadResource", "FestivalSignIn_unlock.png"))
    end
    self:refreshReward(info)
end

function GreenServerNewPlayerLoginBp2026Cell:resetTableView(index, array)
    local x = -275
    if index == 2 then
        x = 36.0
    end
    local length = math.min(#array, 3)
    local new_x = x + (3 - length) * reward_cell_width/2
    self.ui["m_nodeReward"..index]:setPositionX(new_x)
    if #array < 3 then
        self.ui["m_tableView"..index]:setViewSize(cc.size(reward_cell_width * #array, 100))
    end
    self.ui:setTableViewDataSource("m_tableView" .. index, array)
end

function GreenServerNewPlayerLoginBp2026Cell:tableCellAtIndex(view, idx)
	local cell = view:dequeueCell()
	if nil == cell then
		cell = Drequire("game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026RewardCell"):create()
	end
    cell:refreshCell(self.m_rewardData[idx+1])
	return cell
end

return GreenServerNewPlayerLoginBp2026Cell
