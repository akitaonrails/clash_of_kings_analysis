-- 虚空任务领奖
local VoidBattlefieldTaskGetrewardCmd = class("VoidBattlefieldTaskGetrewardCmd", LuaCommandBase)

function VoidBattlefieldTaskGetrewardCmd.create(rewardId)
	local ret = VoidBattlefieldTaskGetrewardCmd.new()
	ret:initWithName("vacant.reward")
	ret:putParam("id", CCInteger:create(tonumber(rewardId)))
	return ret
end

function VoidBattlefieldTaskGetrewardCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict)
    if (type(tbl) == "boolean") then
        return tbl
	end
	if tbl.reward then
        createTableFlyReward(tbl.reward)
    end
    CCSafeNotificationCenter:postNotification("VoidBattlefieldTaskGetReward_INIT")
	return true
end

return VoidBattlefieldTaskGetrewardCmd
