--[[
    世界争霸-竞猜控制类
]]
local WorldCraftQuizController = class("WorldCraftQuizController")

local s_QuizInstance = nil


--[[
    worldCraft.quizInfo  正在进行的竞猜
    参数：
    返回：
        coinCount (long)    玩家当前代币数量
        quizInfo  (array)   竞猜数据
            {
                stage       (int)  赛事阶段  
                startTime   (long) 投注开始时间 
                endTime     (long) 投注截止时间 
                team1
                    {
                        uuid       (string) 队伍id
                        banner     (string) 队伍(队长)国旗
                        name       (string) 队伍名称
                        betSelf    (long)   我投注的数量
                        betTotal   (long)   所有人投注数量总和
                    }
                team2
                    {
                        uuid       (string) 队伍id
                        banner     (string) 队伍(队长)国旗
                        name       (string) 队伍名称
                        betSelf    (long)   我投注的数量
                        betTotal   (long)   所有人投注数量总和
                    }
            }
]]
local QuizInfoCmd = class("QuizInfoCmd", LuaCommandBase)
function QuizInfoCmd:create()
    local ret = QuizInfoCmd.new()
    ret:initWithName("worldCraft.quizInfo")
	return ret
end

function QuizInfoCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then
        return tbl
    end

    -- s_QuizInstance:parseData(tbl)
    s_QuizInstance.coinCount = atoi(tbl.coinCount)
    CCSafeNotificationCenter:postNotification("QuizInfoView:updateInfoView", params)
    return true
end


--[[
    worldCraft.quizBetting  竞猜投注
    参数：
        uuid      (string) 投注所选队伍id
        coinCount (long)   投注数量
    返回：
        coinCount (long)    玩家当前代币数量
        quizInfo  (array)   竞猜数据
            {
                stage       (int)  赛事阶段  
                startTime   (long) 投注开始时间 
                endTime     (long) 投注截止时间 
                team1
                    {
                        uuid       (string) 队伍id
                        banner     (string) 队伍(队长)国旗
                        name       (string) 队伍名称
                        betSelf    (long)   我投注的数量
                        betTotal   (long)   所有人投注数量总和
                    }
                team2
                    {
                        uuid       (string) 队伍id
                        banner     (string) 队伍(队长)国旗
                        name       (string) 队伍名称
                        betSelf    (long)   我投注的数量
                        betTotal   (long)   所有人投注数量总和
                    }
            }
]]
local QuizBettingCmd = class("QuizBettingCmd", LuaCommandBase)
function QuizBettingCmd:create(teamUuid, coinCount)
    local ret = QuizBettingCmd.new()
    ret:initWithName("worldCraft.quizBetting")
    ret:putParam("uuid",  CCString:create(teamUuid))
    ret:putParam("coinCount", CCInteger:create(coinCount))
	return ret
end

function QuizBettingCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then
        return tbl
    end

    -- s_QuizInstance:parseData(tbl)
    s_QuizInstance.coinCount = atoi(tbl.coinCount)
    CCSafeNotificationCenter:postNotification("QuizInfoView:updateInfoView", params)
    return true
end


--[[
    worldCraft.quizHistory  竞猜历史
    参数：
    返回：
        history(array): 竞猜历史数据
            {
                time         (long) 投注时的时间戳
                result       (bool) 竞猜结果 猜对为true
                betTeam      (int)  投注给了哪一方，值为 1 或 2
                coinCount    (long) 投注的代币数量
                winTeam      (int)  战斗胜方，值为 1 或 2
                team1
                    {
                        uuid       (string) 队伍id
                        banner     (string) 队伍(队长)国旗
                        name       (string) 队伍名称 
                    }
                team2
                    {
                        uuid       (string) 队伍id
                        banner     (string) 队伍(队长)国旗
                        name       (string) 队伍名称
                    }
            }
]]
local QuizHistoryCmd = class("QuizHistoryCmd", LuaCommandBase)
function QuizHistoryCmd:create()
    local ret = QuizHistoryCmd.new()
    ret:initWithName("worldCraft.quizHistory")
	return ret
end

function QuizHistoryCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then
        return tbl
    end

    -- s_QuizInstance:parseData(tbl)
    CCSafeNotificationCenter:postNotification("QuizInfoView:updateHistoryView")
    return true
end




function WorldCraftQuizController.getInstance()
    if not s_QuizInstance then
        s_QuizInstance = WorldCraftQuizController.new()
    end

    return s_QuizInstance
end

function WorldCraftQuizController:ctor()

end

function WorldCraftQuizController:parseData(data)
    for k, v in pairs(data) do 
        self[k] = v 
    end
end

function WorldCraftQuizController:getDataByKey(key)
    return self[key]
end

function WorldCraftQuizController:getQuizInfo()
    local cmd = QuizInfoCmd:create()
    cmd:send()
end

function WorldCraftQuizController:quizBetting(teamUuid, coinCount)
    local cmd = QuizBettingCmd:create(teamUuid, coinCount)
    cmd:send()
end

function WorldCraftQuizController:getQuizHistory()
    local cmd = QuizHistoryCmd:create()
    cmd:send()
end

function WorldCraftQuizController:purge()
    s_QuizInstance = nil
end

return WorldCraftQuizController