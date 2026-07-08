DragonTowerRewardsController = class("DragonTowerRewardsController")


local __instance = nil

function DragonTowerRewardsController:ctor()
    -- body
end
function DragonTowerRewardsController.purge()
	if __instance then
        __instance:dtor()
    end
    __instance = nil
end

function DragonTowerRewardsController:dtor()
    -- body
end


function DragonTowerRewardsController.getInstance()
    if nil == __instance then
        __instance = DragonTowerRewardsController.new()
    end
    return __instance
end

function DragonTowerRewardsController:setDragonTowerFloor(floor)
	self.now_floor = floor or 1
end

function DragonTowerRewardsController:getDragonTowerFloor(floor)
	return self.now_floor
end
function DragonTowerRewardsController:getRewardsXMLDataInfo()
	return self.XMLData or {}
end

function DragonTowerRewardsController:initDataFromSever()
	local XMLDataInfo = CCCommonUtilsForLua:getGroupByKey("dragon_tower_layer")
    if nil == XMLDataInfo then
    	return
    end
    self.XMLData = {}
    for k, v in pairs(XMLDataInfo or {}) do
    	local cell = {index = tonumber(k),data = v}
    	self.XMLData[#self.XMLData+1] = cell
    end
    function sortTable(a,b)
    	return a.index < b.index
    end
    table.sort(self.XMLData,sortTable)
    
    local index=1
    self.firstRewards={} --首杀
    self.specialRewards={}
    self.layerRewards={} --挑战
    local rewardIdList = {}
    for k,v in pairs(self.XMLData) do  -- 每层配置不一样 修改

        table.insert(rewardIdList, v.data.easy_reward)
        table.insert(rewardIdList, v.data.hard_reward)
        table.insert(rewardIdList, v.data.medium_reward) 

        table.insert(rewardIdList, v.data.easy_first_reward)
        table.insert(rewardIdList, v.data.medium_first_reward)
        table.insert(rewardIdList, v.data.hard_first_reward)

        table.insert(rewardIdList, v.data.easy_layer_reward)
        table.insert(rewardIdList, v.data.hard_layer_reward)
        table.insert(rewardIdList, v.data.medium_layer_reward)
        
    	index = index + 1
    end
    if #rewardIdList > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardIdList)
    end
end

return DragonTowerRewardsController