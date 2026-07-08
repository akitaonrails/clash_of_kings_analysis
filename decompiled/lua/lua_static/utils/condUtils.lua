-- @Author: tangwen
-- @Date:   2019-05-31 13:20:42
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-03 09:57:03


local utils = utils

local SHOW_INVALID_LOG = false

local conditionHandlerMap = {}	-- key为condition的Type，value为该Type的处理函数

local field_met = {
	__index = function ( t,k )
		if k == "Type" then
			return t[1]
		end

		if k == "Value" then
			return tonumber(t[2])
		end

		if k == "InvalidText" then
			return t[3]
		end
	end
}

function utils.areAllConditionValid(...)
    return utils.areConditionsValid({...})
end

-- 
function utils.areConditionsValid(condArr,...)
	if condArr == nil then
		dump("utils.areConditionsValid", "condArr is nil")
		return true
	end

	if type(condArr) == "string" then
		condArr = string.splitNSep(condArr,"|;")
	end

    for i, cond in ipairs(condArr) do
    	if getmetatable(cond) == nil then
    		setmetatable(cond,field_met)
    	end

        if not utils.isConditionValid(cond,...) then
            return false
        end
    end

    return true
end

function utils.areConditionsValidDetail(condArr,...)
	if condArr == nil then
		dump("utils.areConditionsValid", "condArr is nil")
		return true
	end

	if type(condArr) == "string" then
		condArr = string.splitNSep(condArr,"|;")
	end

	local res
	local flag = true

    for i, cond in ipairs(condArr) do
    	if getmetatable(cond) == nil then
    		setmetatable(cond,field_met)
    	end

        if not utils.isConditionValid(cond,...) then
        	res = res or {}
        	table.insert(res,cond)
        	flag = false
        end
    end

    return flag, res
end

function utils.isConditionValid(cond,...)
    assert(cond, "cond is nil!".. tostring(getmetatable(cond)))
    assert(cond.Type, "condition no Type!")
    local handler = conditionHandlerMap[cond.Type]
    if not handler then
    	dump("utils error", "no handler for condition type %s", cond.Type)
    	return false
    end
    local valid = handler(cond,...)
    if SHOW_INVALID_LOG then
    	dump("isConditionValid", "%s valid %s", cond.Type, tostring(valid))
    end
    return valid
end

-- 城堡等级
conditionHandlerMap["castlelvl"] = function(cond,...)
	local v = cond.Value
	local mlv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
	return mlv >= v
end

-- 战斗力
conditionHandlerMap["battlestrength"] = function(cond,...)
	local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	return _playerInfo:getProperty("battlePower") >= cond.Value
end

-- 是否进联盟
conditionHandlerMap["inalliance"] = function(cond,...)
	local isIn = not not playerInfo:call("isInAlliance")
	return isIn == utils.numberToBool(cond.Value)
end

-- 是否参加
conditionHandlerMap["participate"] = function(cond,...)

end

