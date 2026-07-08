-- 排行小榜处理 只做数据中转 处理和存储到自己的controller或者ui去

local GlobalRankHandler = {}


GlobalRankHandler.Type = {
    BestLord = 1 -- 最强领主
}

local GlobalRankCommand = class("GlobalRankCommand", LuaCommandBase)

function GlobalRankCommand:create(type)
    local ret = GlobalRankCommand.new()
    ret:initWithName("global.rank")
    ret:putParam("moduleType", CCInteger:create(tonumber(type)))
    return ret
end

function GlobalRankCommand:handleReceive(dict)
    -- 不处理 服务器push消息
    return true
end



function GlobalRankHandler:requestRankDataByType(type)
    local cmd = GlobalRankCommand:create(type)
    cmd:send()
end



local function handleCommon(dict, type)
    -- 随便写的 目前只有一个类型 后面类型多了看着改
	CCSafeNotificationCenter:postNotification("post.global.rank.data", dict)
end

local function handleBestLord(dict, type)
    local control = require("game.anniversary11.StrongestLord.StrongestLordController2025").getInstance()
    control:requestCallBack(dict)
end

local _rankTypeHandler = {
    [GlobalRankHandler.Type.BestLord] = handleBestLord
}



function GlobalRankHandler:handlePush(dict)
    -- 接收push数据
    if not dict then
        return
    end
    
    local type = dict.moduleType 
    if type ~= nil then
        type = tonumber(type)
    end
    local handler = _rankTypeHandler[type]
    if handler then
        handler(dict, type)
    end
end

return GlobalRankHandler