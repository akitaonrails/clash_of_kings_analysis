-- 联盟捐献排行榜控制类
local AllianceDonateRankNewController = class("AllianceDonateRankNewController")
local _AllianceDonateRankNewController_ = _AllianceDonateRankNewController_ or nil

-------------------------------------------- 1.联盟成员排行（每日） --------------------------------------------
local AllianceDonateTodayCommand = class("AllianceDonateTodayCommand", LuaCommandBase)
function AllianceDonateTodayCommand:create()
    local ret = AllianceDonateTodayCommand.new()
    ret:initWithName("al.donate.rank.today")
    return ret
end

function AllianceDonateTodayCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgAllianceMemberDonateCommand", params)
    return true
end
----------------------------------------------------------------------------------------

-------------------------------------------- 2.联盟成员排行（每周） --------------------------------------------
local AllianceDonateWeekCommand = class("AllianceDonateWeekCommand", LuaCommandBase)
function AllianceDonateWeekCommand:create()
    local ret = AllianceDonateWeekCommand.new()
    ret:initWithName("al.donate.rank.week")
    return ret
end

function AllianceDonateWeekCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgAllianceMemberDonateCommand", params)
    return true
end
----------------------------------------------------------------------------------------

-------------------------------------------- 3.联盟成员排行（历史）--------------------------------------------
local AllianceDonateAllCommand = class("AllianceDonateAllCommand", LuaCommandBase)
function AllianceDonateAllCommand:create()
    local ret = AllianceDonateAllCommand.new()
    ret:initWithName("al.donate.rank.all")
    return ret
end

function AllianceDonateAllCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgAllianceMemberDonateCommand", params)
    return true
end
----------------------------------------------------------------------------------------

-----------------------------------------------------------------
function AllianceDonateRankNewController.getInstance()
    if not _AllianceDonateRankNewController_ then
        _AllianceDonateRankNewController_ = AllianceDonateRankNewController.new()
    end
    return _AllianceDonateRankNewController_
end

function AllianceDonateRankNewController:ctor()
    
end

function AllianceDonateRankNewController:purge()
	
end

-- 请求成员捐献协议
function AllianceDonateRankNewController:requestMemberDonateData(type)
    local reqCmd = nil 
    if type == 1 then -- 每日
        reqCmd = AllianceDonateTodayCommand:create()
    elseif type == 2 then -- 每周
        reqCmd = AllianceDonateWeekCommand:create()
    else -- 历史
        reqCmd = AllianceDonateAllCommand:create()
    end
    if reqCmd then
        reqCmd:send()
    end
end

return AllianceDonateRankNewController
