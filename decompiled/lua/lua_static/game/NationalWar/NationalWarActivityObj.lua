
local NationalWarActivityObj = class("NationalWarActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function NationalWarActivityObj.create( params )
	Dprint("NationalWarActivityObj.create")
	local ret = NationalWarActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function NationalWarActivityObj:parse( params )
	-- Dprint("NationalWarActivityObj:parse")
	ActivityEventObjForLua.parse(self, params)
end

function NationalWarActivityObj:getCurActivityStageAndLeftTime( )
	-- Dprint("NationalWarActivityObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function NationalWarActivityObj:getGameTickStr( )
	-- Dprint("NationalWarActivityObj:getGameTickStr")
	return self:getNormalGameTickStr()
end

function NationalWarActivityObj:requestActivityDetail(  )
	
end

return NationalWarActivityObj