--[[ 
    修改旗帜控制类
    2020.6.11   Awen
 ]]

local ChangeFlagController = class("ChangeFlagController")
local _instance = _instance or nil

--[[
    ChangeFlagShowCommand

    countryBanner.showBanner 设置玩家是否要展示国旗
        客户端发送：
        isShowBanner（int） 0表示不显示  1表示显示 
        返回：
        isShowBanner（int） 0表示不显示  1表示显示 
]]
local ChangeFlagShowCommand = class("ChangeFlagShowCommand", LuaCommandBase)
function ChangeFlagShowCommand.req(isShow)
    local cmd = ChangeFlagShowCommand.new()
    cmd:initWithName("countryBanner.showBanner")
    cmd:putParam("isShowBanner", CCInteger:create(isShow))
	cmd:send()
end

function ChangeFlagShowCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

	return true
end

---------------------------------------
function ChangeFlagController.getInstance()
    if not _instance then 
        _instance = ChangeFlagController.new() 
    end
    return _instance
end

function ChangeFlagController:reqSwitchShowBanner()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local isShowBanner = playerInfo:getProperty("isShowBanner") > 0 and 0 or 1
    playerInfo:setProperty("isShowBanner", isShowBanner)

	local index = WorldController:call("getInstance"):call("getSelfCityIndex")
	local cityInfo = WorldController:call("getCityInfoByIndex", index)
	if cityInfo then
		cityInfo:setProperty("isShowBanner", isShowBanner)
		cityInfo:call("setNeedRecreateCity", true)
		cityInfo:call("setRecreateCityTime", 0)
	end
    
    ChangeFlagShowCommand.req(isShowBanner)
end

function ChangeFlagController:isShowBanner()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    return playerInfo:getProperty("isShowBanner") > 0
end

return ChangeFlagController