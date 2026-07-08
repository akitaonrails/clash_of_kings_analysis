-- 联盟活跃控制类，包含服务器协议与数据逻辑
local AllianceActiveController = class("AllianceActiveController")
local _AllianceActiveController_ = _AllianceActiveController_ or nil

---------------------- 1.联盟活跃信息 --------------------------------
local AllianceActiveInfoCommand = class("AllianceActiveInfoCommand", LuaCommandBase)
function AllianceActiveInfoCommand:create()
    local ret = AllianceActiveInfoCommand.new()
    ret:initWithName("aliance_activity.info")
    return ret
end

function AllianceActiveInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    -- Dprint("AllianceActiveInfoCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgAllianceActiveInfo", params)

    return true
end
----------------------------------------------------------------

-------------------------- 2.联盟俸禄信息 --------------------------------
local AllianceSalaryInfoCommand = class("AllianceSalaryInfoCommand", LuaCommandBase)
function AllianceSalaryInfoCommand:create()
    local ret = AllianceSalaryInfoCommand.new()
    ret:initWithName("aliance_activity.award")
    return ret
end

function AllianceSalaryInfoCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    -- Dprint("AllianceSalaryInfoCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgAllianceSalaryInfo", params)
    return true
end
----------------------------------------------------------------------

-----------------------------------------------------------------
function AllianceActiveController.getInstance()
    if not _AllianceActiveController_ then
        _AllianceActiveController_ = AllianceActiveController.new()
    end
    return _AllianceActiveController_
end

function AllianceActiveController:ctor()
    
end

function AllianceActiveController:purge()
    
end

-- 请求活跃度命令
function AllianceActiveController:requestActiveInfoData()
    local reqCmd = AllianceActiveInfoCommand:create()
    reqCmd:send()
end

-- 请求联盟俸禄命令
function AllianceActiveController:requestSalaryInfoData()
    local reqCmd = AllianceSalaryInfoCommand:create()
    reqCmd:send()
end

-- 获取奖励比例
function AllianceActiveController:getAllianceRewardRatio(aRankConfig)
    local magnify = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_activity_rank", aRankConfig, "magnify")) or 1
    return magnify
end

-- 获取个人等级奖励信息
function AllianceActiveController:getAllianceRewardTbl(aRankConfig, mActivity)
    local k1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_activity_phase_rewad", "k1")

    local rewardTbl = {}
    local numRatio = self:getAllianceRewardRatio(aRankConfig)
    if k1 ~= "" then
        local rewardStrArr = string.split(k1, "|")
        for i=1, #rewardStrArr do 
            local oneData = {}
            local rd_str = rewardStrArr[i]
            local rd_arr = string.split(rd_str, ",")
            oneData.type = 7
            oneData.value = {}
            oneData.value.id = rd_arr[1]
            oneData.value.num = tonumber(rd_arr[2]) * numRatio
            oneData.lv = tonumber(rd_arr[3]) or i
            oneData.curLv = tonumber(mActivity) or 0
            table.insert(rewardTbl, #rewardTbl+1, oneData)
        end
    end
    return rewardTbl
end

-- 获取联盟排行奖励
function AllianceActiveController:getAllianceRankRdInfo()
    local rankRdData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_activity_rank")
    if xmlData then
        for k,v in pairs(xmlData) do
            local oneData = {}
            oneData.id = v.id
            local rankArr = string.split(v.rankrange, "-")
            oneData.left = tonumber(rankArr[1])
            oneData.right = tonumber(rankArr[2])
            oneData.rwTbl = self:getAllianceRewardTbl(v.id, "0")
            table.insert( rankRdData, #rankRdData + 1, oneData )
        end
    end
    table.sort( rankRdData, function(a, b) return tonumber(a.id) < tonumber(b.id) end )
    return rankRdData
end

-- 获取当前等级和下一级联盟信息
function AllianceActiveController:getAllianceDetailInfo(aRank)
    local curRank = tonumber(aRank) or 0
    if aRank == "2147483647" then
        curRank = 0
    end

    local allianceData = {}
    local rankData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_activity_rank")
    if xmlData then
        for k,v in pairs(xmlData) do
            local oneData = v
            local rankArr = string.split(v.rankrange, "-")
            oneData.leftNum = tonumber(rankArr[1])
            oneData.rightNum = tonumber(rankArr[2])
            table.insert( rankData, #rankData + 1, oneData )
        end
    end
    table.sort( rankData, function(a, b) return tonumber(a.id) > tonumber(b.id) end )
    allianceData.cRank = curRank
    allianceData.cData = {}
    allianceData.nData = {}
    if #rankData > 1 then
        if curRank == 0 then
            allianceData.nData = rankData[1] 
        else
            for i=1, #rankData do 
                local pre = rankData[i]
                if curRank >= pre.leftNum and (curRank <=pre.rightNum or pre.rightNum == 0) then
                    allianceData.cData = pre
                    if i == #rankData then
                        allianceData.nData = {}
                    else
                        allianceData.nData = rankData[i+1] 
                    end
                end
            end
        end
    end
    return allianceData
end

-- 获取不同等级联盟的颜色
function AllianceActiveController:getColorByQuality(quality)
    --白色   1  c7beb3 199, 190, 179 
    -- 绿色  2  56e578 86, 229, 120
    -- 蓝色  3  4599f8 69, 153, 248
    -- 紫色  4  af49ea 175, 73, 234
    -- 橙色  5  e8771f 232, 119, 31
    -- 金色  6   edd538  237, 213, 56

    local index = math.max(1, tonumber(quality) or 1)
    index = math.min(index, 6)
    local colorArr = {
        {rgb=cc.c3b(199, 190, 179),rgba="c7beb3ff"},
        {rgb=cc.c3b(86, 229, 120),rgba="56e578ff"},
        {rgb=cc.c3b(69, 153, 248),rgba="4599f8ff"},
        {rgb=cc.c3b(175, 73, 234),rgba="af49eaff"},
        {rgb=cc.c3b(232, 119, 31),rgba="e8771fff"},
        {rgb=cc.c3b(237, 213, 56),rgba="edd538ff"},
    }
    return colorArr[index]
end

-- 获取个人活跃度进度
function AllianceActiveController:getPersonActiveRatio(aScore)
    local ratioInfo = {left=0,right=0}
    local scoreData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_activity_phase")
    if xmlData then
        for k,v in pairs(xmlData) do
            local oneData = v
            local scoreArr = string.split(v.score, "-")
            oneData.left = tonumber(scoreArr[1])
            oneData.right = tonumber(scoreArr[2])
            table.insert( scoreData, #scoreData + 1, oneData )
        end
    end
    table.sort( scoreData, function(a, b) return tonumber(a.level) < tonumber(b.level) end )
    local score = tonumber(aScore) or 0
    score = math.max(score, 0)
    if #scoreData > 1 then
        if score == 0 then
            ratioInfo.left = 0
            ratioInfo.right = scoreData[1].left
        else
            for i=1, #scoreData do 
                local pre = scoreData[i]
                if score >= pre.left and (score <=pre.right or pre.right == 0)then
                    ratioInfo.left = pre.left
                    ratioInfo.right = pre.right
                end
            end
        end
    end
    return ratioInfo
end

function AllianceActiveController:getMyAllianceRank(rankData) 
    local playerInfo = GlobalData:call("getPlayerInfo")
    local selfAllianceId = playerInfo:call("getAllianceId")
    local rank = 0
    for i=1, #rankData do
        local aliUid = rankData[i].aliUid
        if  aliUid == selfAllianceId then
            rank = tonumber(rankData[i].rank)
        end
    end 
    return rank
end

return AllianceActiveController
