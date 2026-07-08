---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE入口 命令类
---------------------------------------------------------------------------------------------
local PveEntranceQuery = class("PveEntranceQuery")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEntranceQuery:ctor()
    self.pveEntranceMgr = PveEntranceMgr.getInstance()
end
---------------------------------------------------------------------------------------------
-- getRankData -- 获取任务数据
---------------------------------------------------------------------------------------------
function PveEntranceQuery:getRankData()
    local model = self.pveEntranceMgr:getEntranceModel()
    return model:getRankPageData()
end
---------------------------------------------------------------------------------------------
-- getData -- 获取页面数据
---------------------------------------------------------------------------------------------
function PveEntranceQuery:getData()
    local model = self.pveEntranceMgr:getEntranceModel()
    return model:getData()
end
---------------------------------------------------------------------------------------------
-- getMyRankData -- 获取玩家排名
---------------------------------------------------------------------------------------------
function PveEntranceQuery:getMyRankData()
    local model = self.pveEntranceMgr:getEntranceModel()
    return model:getMyRankData()
end
---------------------------------------------------------------------------------------------
-- checkOpen -- 检测活动是否开启
---------------------------------------------------------------------------------------------
function PveEntranceQuery:checkOpen()
	return not isCrossServerNow() and self:isActFunOpen() and self:isResReady() 
    and ActivityController.getInstance():isActivityOpenWithTime(self:getActId())
end
---------------------------------------------------------------------------------------------
-- isActFunOpen -- 检测开关是否开启
---------------------------------------------------------------------------------------------
function PveEntranceQuery:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('cross_pve')
end
---------------------------------------------------------------------------------------------
-- isResReady -- 检测资源是否下载完毕
---------------------------------------------------------------------------------------------
function PveEntranceQuery:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("PVE2023_face"))
end
---------------------------------------------------------------------------------------------
-- getActId -- 获取活动id
---------------------------------------------------------------------------------------------
function PveEntranceQuery:getActId(  )
    return "57708"
end
---------------------------------------------------------------------------------------------
-- checkCanEnter -- 检测是否可以进入pve
---------------------------------------------------------------------------------------------
function PveEntranceQuery:checkCanEnter()
    local data = self:getData()
    if data.isJoin == '1' then
        return true
    end
    local endTime = tonumber(data.rankInvalidTime or 0) / 1000
    if data.isInRankAndNotInvalid ~= '1' or endTime < getTimeStamp() then
        local limitCond = atoi(data.nowPlayer) >= atoi(data.playerNumLimit)
        if limitCond then
            return false
        end
    end
    if data.isInRankAndNotInvalid ~= '1' and atoi(data.basePowerMin) > atoi(data.basePower) then
        return false
    end
    if atoi(data.armyNumMin) > atoi(data.armyNum) then
        return false
    end 
    return true
end
---------------------------------------------------------------------------------------------
-- getConverConfig -- 获取英雄、龙的配置数据
---------------------------------------------------------------------------------------------
function PveEntranceQuery:getConverConfig(convert_id)
    local subData = luaXmlController:getGroupByKey('luaxml_pve_attribute_convert_sub')
    local mainData = luaXmlController:getGroupByKey('luaxml_pve_attribute_convert_main')
    local config = {}
    if subData[convert_id] then
        config.subData = subData[convert_id]
        config.mainData = mainData[subData[convert_id].groupid]
    end
    return config
end
---------------------------------------------------------------------------------------------
-- getConverConfig -- 获取当前转换积分
---------------------------------------------------------------------------------------------
function PveEntranceQuery:getCurConvertScore()
    local data = self:getData()
    return atoi(data.convertScore)
end

function PveEntranceQuery:getCurConvertPower()
    local data = self:getData()
    return atoi(data.convertPower)
end

---------------------------------------------------------------------------------------------
-- checkTaskCanGet -- 检查是否有可领取奖励
---------------------------------------------------------------------------------------------
function PveEntranceQuery:checkTaskCanGet()
    local data = self:getData()
    local taskData = data.tasks
    if table.isNilOrEmpty(taskData) then
        return false
    end
    local taskSortData = {}
    for k, v in ipairs (taskData) do
        table.insert(taskSortData,v)
    end
    
    table.sort(taskSortData, function(a, b)
        if a.isReceive ~= b.isReceive then
            return atoi(a.isReceive) < atoi(b.isReceive)
        else
            return atoi(a.order) < atoi(b.order)
        end
    end)

    local dealGroup = 0
    local redPot = 0
    for k, v in ipairs(taskSortData) do
        if v.isReceive == "0" 
        and atoi(v.group) ~= dealGroup then
            dealGroup = atoi(v.group)
            if atoi(v.progress) >= atoi(v.targetNum) then
                redPot = redPot + 1
            end
        end
    end
    return redPot > 0
end
---------------------------------------------------------------------------------------------
-- getRankLimitNum -- 获取展示是否加入人数限制
---------------------------------------------------------------------------------------------
function PveEntranceQuery:getRankLimitNum()
    local model = self.pveEntranceMgr:getEntranceModel()
    return model:getShowJoinFlag()
end
---------------------------------------------------------------------------------------------
-- getRankTotalPageNum -- 获取排行榜最大页数
---------------------------------------------------------------------------------------------
function PveEntranceQuery:getRankTotalPageNum()
    local model = self.pveEntranceMgr:getEntranceModel()
    return model:getTotalPageNum()
end
---------------------------------------------------------------------------------------------
-- getRankTotalPageNum -- 获取排行榜最大页数
---------------------------------------------------------------------------------------------
function PveEntranceQuery:getCurSelectName()
    local data = self:getData()
    if not string.isNilOrEmpty(data.convertId) then
        local convertArr = data.convertArr
        local curConvert = table.find(convertArr, function(cur)
            return cur.id == data.convertId
        end)
        if curConvert then
            local convert_type = curConvert.subData.type
            if convert_type == '1' then
                local heroInfo = curConvert.funData
                local heroNeedPieces = string.split(tostring(heroInfo.need_pieces), ";")
                return getLang(heroInfo.name)
            elseif convert_type == '2' then
                return getLang(curConvert.funData.name)
            end
        end
    end
    return ''
end
---------------------------------------------------------------------------------------------
-- getRefreshTimerKey -- 获取刷新定时器关键字
---------------------------------------------------------------------------------------------
function PveEntranceQuery:getRefreshTimerKey()
    return 'PveEntrance_ReqData'
end
return PveEntranceQuery