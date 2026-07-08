
local SeaWarActivityObj = class("SeaWarActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function SeaWarActivityObj.create( params )
	Dprint("SeaWarActivityObj.create")
	local ret = SeaWarActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function SeaWarActivityObj:parse( params )
	ActivityEventObjForLua.parse(self, params)
	
end

function SeaWarActivityObj:isRelatedSwitchOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("sa_war_map") then
		return true
	end
    return false
end

function SeaWarActivityObj:getCurActivityStageAndLeftTime( )
	return self:getNormalCurActivityStageAndLeftTime()
end

function SeaWarActivityObj:getGameTickStr( )
	return self:getNormalGameTickStr()
end

function SeaWarActivityObj:requestActivityDetail(  )
	
end

return SeaWarActivityObj