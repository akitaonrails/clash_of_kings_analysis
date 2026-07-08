-- @Author: yanwei
-- @Date: 2022-02-25 16:37:36
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-25 16:37:36
-- 圣物消息类
local RelicCmd = class('RelicCmd')

function RelicCmd:create()
    local cmdManage = RelicCmd.new()
    cmdManage:initView()
    return cmdManage
end

function RelicCmd:initView()
    
end

function RelicCmd:reqTest()
    utils.requestServer('relic.test', {{"num",CCInteger:create(1)}, {'actId', CCString:create(1)}}, nil, function ( tbl )
        local model = RelicController:getInstance():getRelicModel()
        -- gNotifierCenter:trigger(Events.LuckyPlatinumLottery, tbl)
	end )
end

--[[
基础的数据结构

relicObj:圣器基础属性（通用返回的）
| 参数    | 说明     | 数据类型 |
| ------- | -------- | -------- |
| relicId | 圣器Id   | String   |
| level   | 圣器等级 | int      |
|buildingId | 关联的建筑id | String

bulidingObj: 建筑Obj
| 参数       | 说明                           | 数据类型 |
| ---------- | ------------------------------ | -------- |
| bulidingId | 建筑Id                         | String   |
| unlocks    | 3解锁的数量                    | int      |
| relics     | relicId1;relicId2 圣器组字符串 | String   |

relicDrawObj 抽卡位置Obj
| 参数    | 说明                    |
| ------- | ----------------------- |
| index   | 抽奖位置                |
| relicId | 圣器Id组                |
| lock    | 是否锁定 1.锁定 2未锁定 |
]]

--[[
getRelicList :圣物列表
返回
groupIds:解锁的组[groupId1,groupId2]
relicList: 只发拥有的
    {key = relicId value = relicObj}
bulidingList:
    {key = bulidingId value = bulidingObj}  
]]
function RelicCmd:reqGetRelicList()
    local params = nil
    utils.requestServer('relic.getRelicList', params, nil, function ( tbl )
        local model = RelicController:getInstance():getRelicModel()
        model:parse(tbl)
        gNotifierCenter:trigger(Events.RelicOnGetRelicList, tbl)
	end )
end

--[[
    getLuckInfo 奖池信息
| 参数       | 说明                           | 数据类型  |
| ---------- | ------------------------------ | --------- |
| luckNum    | 当前幸运积分、最大幸运值走配表 | int       |
| relicIds   | 圣器Id组 relicId1;relicId2     | String    |
| endTime    | 结束时间                       | long      |
| relicDraws | [relicDrawObj] 数组            | jsonArray |
]]

function RelicCmd:reqGetLuckInfo()
    local params = nil
    utils.requestServer('relic.getLuckInfo', params, nil, function ( tbl )
        local model = RelicController:getInstance():getRelicModel()
        model:parseGetLuckInfo(tbl)
        gNotifierCenter:trigger(Events.RelicOnGetLuckInfo, tbl)
	end )
end

--[[
luckDraw 抽圣器功能

| 参数  | 说明       |
| ----- | ---------- |
| count | 可抽奖次数 |

返回：数组包含下列属性：具体抽奖属性

| 参数       | 说明                                                   | 数据类型  |
| ---------- | ------------------------------------------------------ | --------- |
| relicDraws | [relicDrawObj] 数组                                    | jsonArray |
| relicList  | {key = relicId value = relicObj} 如果没抽中 此列不返回 | 字典      |
| luckNum    | 当前幸运积分                                           | int       |
| rewards  | 转化为碎片   |
|relicRwdDraws   抽中后展示用的
]]
function RelicCmd:reqLuckDraw(count)
    local params = {{"count",CCInteger:create(count)}}
    utils.requestServer('relic.luckDraw', params, nil, function ( tbl )
        local model = RelicController:getInstance():getRelicModel()
        model:parseLuckDraw(tbl)
        gNotifierCenter:trigger(Events.RelicOnLuckDaw, tbl)
	end )
end

--[[
4.locking  锁定 index 锁定的位置 0开始
参数
index锁定的位置

返回：
| 参数    | 说明                   |
| ------- | ---------------------- |
| index   | 锁定的位置             |
| relicId | 圣器Id                 |
| isLock  | 是否锁定 1.锁定 2.解锁 |
]]
function RelicCmd:reqLocking(index)
    local params = {{"index",CCInteger:create(tonumber(index))}}
    utils.requestServer('relic.locking', params, nil, function ( tbl )
        local model = RelicController:getInstance():getRelicModel()
        tbl.index = index
        model:parseLocking(tbl)
        gNotifierCenter:trigger(Events.RelicOnLocking, tbl)
	end )
end

--[[
exchangeRelic

参数:
| 参数    | 说明   |
| ------- | ------ |
| relicId | 圣器Id |

返回数据：
| 参数     | 说明         |
| -------- | ------------ |
| relicObj | 参考上面一样 |
| luckNum  | 幸运积分     |
| rewards  | 转化为碎片   |
]]
function RelicCmd:reqExchangeRelic(relicId)
    local params = {{"relicId",CCString:create(relicId)}}
    utils.requestServer('relic.exchangeRelic', params, nil, function ( tbl )
        local model = RelicController:getInstance():getRelicModel()
        model:parseExchangeRelic(tbl)
        gNotifierCenter:trigger(Events.RelicOnExchangeRelic, tbl)
	end )
end

--[[
unlockSlotPos 解锁槽位（金币解锁）

| 参数                | 说明       |
| ------------------- | ---------- |
| buildingId          | 建筑ID     |

返回：bulidingObj
]]
function RelicCmd:reqUnlockSlotPos(buildingId)
    local params = {{"buildingId",CCString:create(buildingId)}}
    utils.requestServer('relic.unlockSlotPos', params, nil, function ( tbl )
        local model = RelicController:getInstance():getRelicModel()
        model:parseUnlockSlotPos(tbl)
        gNotifierCenter:trigger(Events.RelicOnUnlockSlotPos, tbl)
	end )
end

--[[
consecrate 放入圣物

| 参数       | 说明            |
| ---------- | --------------- |
| buildingId | 建筑Id          |
| index      | 下标位置从0开始 |
| relicId    | 圣器Id          |

返回：
bulidingList   变化的建筑
relicObjs 变化了的圣器对象
]]
function RelicCmd:reqConsecrate(buildingId, index, relicId)
    local params = {
        {"buildingId",CCString:create(buildingId)},
        {"relicId",CCString:create(relicId)},
        {"index",CCInteger:create(index)},
    }
    utils.requestServer('relic.consecrate', params, nil, function ( tbl )
        local model = RelicController:getInstance():getRelicModel()
        tbl.relicId = relicId
        tbl.index = index
        tbl.buildingId = buildingId
        model:parseConsecrate(tbl)
        gNotifierCenter:trigger(Events.RelicOnConsecrate, tbl)
	end )
end

--[[
    un_consecrate 卸下
    参数
    buildingId 建筑Id
    index 下标位置从0开始

    返回
    bulidingObj  变化的建筑
    relicObj 变化了的圣器对象
]]
function RelicCmd:reqUnconsecrate(relicId)
    local params = {
        {"relicId",CCString:create(relicId)},
    }
    utils.requestServer('relic.un_consecrate', params, nil, function ( tbl )
        local model = RelicController:getInstance():getRelicModel()
        model:parseUnconsecrate(tbl)
        gNotifierCenter:trigger(Events.RelicOnUnconsecrate, tbl)
	end )
end


--[[
    upLevelRelic圣器升级
参数：
relicId 圣器Id

返回
relicObj 圣器对象
]]
function RelicCmd:reqUpLevelRelic(relicId)
    local params = {{"relicId",CCString:create(relicId)}}
    utils.requestServer('relic.upLevelRelic', params, nil, function ( tbl )
        local model = RelicController:getInstance():getRelicModel()
        model:parseUpLevelRelic(tbl)
        gNotifierCenter:trigger(Events.RelicOnUpLevelRelic, tbl)
	end )
end

return RelicCmd