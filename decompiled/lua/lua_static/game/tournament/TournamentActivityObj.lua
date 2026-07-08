local TournamentActivityObj = class("TournamentActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function TournamentActivityObj.create( params )
	Dprint("TournamentActivityObj.create")
	local ret = TournamentActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function TournamentActivityObj:parse( params )
	-- Dprint("TournamentActivityObj:parse")
	ActivityEventObjForLua.parse(self, params)
end

function TournamentActivityObj:getCurActivityStageAndLeftTime( )
    -- Dprint("TournamentActivityObj:getCurActivityStageAndLeftTime")
    return ActivityStage.ActivityStage_Running, -2
end

function TournamentActivityObj:getGameTickStr( )
	-- Dprint("TournamentActivityObj:getGameTickStr")

    local tInstance = require("game.tournament.TournamentController").getInstance()
    if tInstance:getCurrentRaceData("status") then
        local status = tInstance:getCurrentRaceData("status")
        local txt = tInstance:getTextStr(status)
        if #txt > 0 then
            local nextTime = atoi(TournamentControllerInst:getCurrentRaceData("nextTime"))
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

function TournamentActivityObj:requestActivityDetail(  )
    local tInstance = require("game.tournament.TournamentController").getInstance()
    if tInstance:isOpen() then tInstance:requestLadderInfo(0) end
end

return TournamentActivityObj