

local FortressActivityObj = class("FortressActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function FortressActivityObj.create( params )
	MyPrint("FortressActivityObj.create")
	local ret = FortressActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function FortressActivityObj:parse( params )
	MyPrint("ActivityEventObjForLua:parse")
	ActivityEventObjForLua.parse(self, params)

	require("game.fortress.FortressController")
	FortressController.getInstance():parseActivityPanelInfo(params)
end

function FortressActivityObj:getCurActivityStageAndLeftTime(  )
	-- MyPrint("FortressActivityObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function FortressActivityObj:getGameTickStr( )
	-- MyPrint("FortressActivityObj:getGameTickStr")
	local now = GlobalData:call("getWorldTime")
	if now % 10 < 5 then
		return self:getNormalGameTickStr()
	else
		require("game.fortress.FortressController")
		-- 105835=阶段：{0}/{1}
		local curStageData = FortressController.getInstance():getCurStageData()
		-- MyPrint("curStageData ", curStageData)
		-- dump(curStageData, "curStageData")
		if nil == curStageData then
			return self:getNormalGameTickStr()
		else
			local str = getLang("105835", tostring(tonumber(curStageData:getCurStage()) + 1), "9")
			return str .. " " .. curStageData:getName()
		end
	end
end

function FortressActivityObj:requestActivityDetail(  )
	-- MyPrint("FortressActivityObj:requestActivityDetail")
	require("game.fortress.FortressController")
	FortressController.getInstance():startGetPointData()
end

return FortressActivityObj