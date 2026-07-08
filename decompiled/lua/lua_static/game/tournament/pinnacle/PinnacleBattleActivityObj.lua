local PinnacleBattleActivityObj = class("PinnacleBattleActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function PinnacleBattleActivityObj.create( params )
	Dprint("PinnacleBattleActivityObj.create")
	local ret = PinnacleBattleActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function PinnacleBattleActivityObj:parse( params )
	Dprint("PinnacleBattleActivityObj:parse")
	ActivityEventObjForLua.parse(self, params)
end

function PinnacleBattleActivityObj:getCurActivityStageAndLeftTime( )
    -- Dprint("PinnacleBattleActivityObj:getCurActivityStageAndLeftTime")
    return ActivityStage.ActivityStage_Running, -2
end

function PinnacleBattleActivityObj:getGameTickStr( )
	-- Dprint("PinnacleBattleActivityObj:getGameTickStr")

    
    if PinnacleControllerInst:getCurrentRaceData("status") then
        local status = PinnacleControllerInst:getCurrentRaceData("status")
        local txt = PinnacleControllerInst:getTextStr(status)
        if #txt > 0 then
            local nextTime = atoi(PinnacleControllerInst:getCurrentRaceData("nextTime"))
            local now = GlobalData:call("getTimeStamp")
            local remain = nextTime - now
            remain = remain > 0 and format_time(remain) or "——"
            return txt[1] .. remain
        else
            return ""
        end
    else
        return self:getNormalGameTickStr()
    end
end

function PinnacleBattleActivityObj:requestActivityDetail(  )
    if PinnacleControllerInst:isOpen() then PinnacleControllerInst:requestLadderInfo(0) end
end

return PinnacleBattleActivityObj