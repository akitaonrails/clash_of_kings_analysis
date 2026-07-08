--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        回归招募 活动数据                                       *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]
local BackServerRecruitActivityObj = class("BackServerRecruitActivityObj", function (	)
    return ActivityEventObjForLua:call("create")
end)

function BackServerRecruitActivityObj.create( params )
	local ret = BackServerRecruitActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

function BackServerRecruitActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
    local data = dictToLuaTable(params)
    self.callReturnState = data.callReturnState
end

function BackServerRecruitActivityObj:getCurActivityStageAndLeftTime(  )
	return self:getNormalCurActivityStageAndLeftTime()
end

function BackServerRecruitActivityObj:getGameTickStr( )
	return self:getNormalGameTickStr()
end

return BackServerRecruitActivityObj