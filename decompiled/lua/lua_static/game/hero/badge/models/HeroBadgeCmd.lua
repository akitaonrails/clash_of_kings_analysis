-- @Author: yanwei
-- @Date: 2021-02-25 16:35:50
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-02-25 16:35:50
-- 英雄信物协议
local HeroBadgeController = require('game.hero.badge.HeroBadgeController')
local HeroBadgeCmd = class('HeroBadgeCmd')

function HeroBadgeCmd:create()
    local cmdManage = HeroBadgeCmd.new()
    cmdManage:initView()
    return cmdManage
end

function HeroBadgeCmd:initView()
    
end

-- local HeroBadgeDebug = Drequire('game.hero.badge.models.HeroBadgeDebug')
-- if HeroBadgeDebug.Debug then
--     function utils.requestServer(name, params, localArg, callFunc)
--         -- Debug Test
--         Dprint('heroBadge-request:', name)
--         local tab = HeroBadgeDebug[name]
--         if tab then
--             local entry = nil
--             entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt)
--                 if entry then
--                     cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entry)
--                 end
--                 Dprint('heroBadge-response:')
--                 dump(tab)
--                 callFunc(tab)
--             end, 0.01, false)
--         end
--     end
-- end

function HeroBadgeCmd:reqTest()
    utils.requestServer('heroBadge.test', {{"num",CCInteger:create(1)}, {'actId', CCString:create(1)}}, nil, function ( tbl )
        local model = HeroBadgeController:getInstance():getBadgeModel()
        -- gNotifierCenter:trigger(Events.LuckyPlatinumLottery, tbl)
	end )
end
--------------------信物---------------------
--[[
    信物列表
heroBadge.badgeList
参数:无
返回:
	list|array|信物列表
        |obj|信物
            uuid|string|信物唯一id
			itemId|string|信物配置id
			level|int|等级
            exp|int|当前等级的经验值
			star|int|星级
			power|int|战斗力
			lock|int|是否被锁定（0,未锁定;1,已锁定）
			put|int|（0,为未被装备;英雄id,装备在那个英雄身上）
            effect|string|   格式: 属性id;属性值|属性id;属性值
            baseEffect 0级时的基础值 格式: 52150001;0.2

]]
function HeroBadgeCmd:reqBadgeList()
    utils.requestServer('heroBadge.badgeList', nil, nil, function ( tbl )
        -- dump(tbl, 'heroBadge.badgeList')
        local model = HeroBadgeController:getInstance():getBadgeModel()
        model:parse(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnBadgeList, tbl)
	end )
end
--[[
    装备信物
heroBadge.putOn
参数:
	heroId|int|英雄id
	badgeUuid|string|信物唯一id
返回:
	info 信物信息

]]
function HeroBadgeCmd:reqPutOn(heroId, badgeUuid)
    local control = HeroBadgeController:getInstance()
    local model = control:getBadgeModel()
    if not control:canOperateHero(heroId) then
        return
    end

    local params = {{"heroId", CCInteger:create(tonumber(heroId))}, {"badgeUuid", CCString:create(badgeUuid)}}
    utils.requestServer('heroBadge.putOn', params, nil, function ( tbl )
        tbl.heroId = heroId
        tbl.badgeUuid = badgeUuid
        model:dealPutOn(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnPutOn, tbl)
	end )
end
--[[
    卸载信物
heroBadge.putOff
参数:
	badgeUuid|string|信物唯一id
返回:无错误码视为成功
]]
function HeroBadgeCmd:reqPutOff(badgeUuid)
    local control = HeroBadgeController:getInstance()
    local model = control:getBadgeModel()
    if not control:canOperateBadge(badgeUuid) then
        return
    end

    utils.requestServer('heroBadge.putOff', {{"badgeUuid", CCString:create(badgeUuid)}}, nil, function ( tbl )
        tbl.badgeUuid = badgeUuid
        model:dealPutOff(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnPutOff, tbl)
	end )
end
--[[
    强化信物
heroBadge.upgrade
参数:
	badgeUuid|string|信物唯一id
返回:
    info 信物信息
]]
function HeroBadgeCmd:reqUpgrade(badgeUuid)
    local control = HeroBadgeController:getInstance()
    local model = control:getBadgeModel()
    if not control:canOperateBadge(badgeUuid) then
        return
    end

    local params = {{"badgeUuid", CCString:create(badgeUuid)}}
    utils.requestServer('heroBadge.upgrade', params, nil, function ( tbl )
        model:dealUpgrade(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnUpgrade, tbl)
	end )
end

--[[
    强化信物
heroBadge.upgrade
参数:
	badgeUuid|string|信物唯一id
返回:
    info 信物信息
]]
function HeroBadgeCmd:reqAdvance(badgeUuid)
    local control = HeroBadgeController:getInstance()
    local model = control:getBadgeModel()
    if not control:canOperateBadge(badgeUuid) then
        return
    end

    local params = {{"badgeUuid", CCString:create(badgeUuid)}}
    utils.requestServer('heroBadge.advance', params, nil, function ( tbl )
        model:dealAdvance(tbl, badgeUuid)
        gNotifierCenter:trigger(Events.HeroBadgeOnAdvance, tbl)
	end )
end

--[[
    获取强化信物材料
heroBadge.upgrade
参数:
	badgeUuid|string|信物唯一id
返回:
    info 信物信息
]]
function HeroBadgeCmd:reqAdvanceItems(badgeUuid)
    local control = HeroBadgeController:getInstance()
    local model = control:getBadgeModel()
    if not control:canOperateBadge(badgeUuid) then
        return
    end

    local params = {{"badgeUuid", CCString:create(badgeUuid)}}
    utils.requestServer('heroBadge.getItem', params, nil, function ( tbl )
        gNotifierCenter:trigger(Events.HeroBadgeOnAdvanceItems, tbl)
	end )
end

--[[
    信物升星
heroBadge.upStar
参数:
	badgeUuid|string|信物唯一id
返回:
	info: obj

]]
function HeroBadgeCmd:reqUpStar(badgeUuid)
    local control = HeroBadgeController:getInstance()
    local model = control:getBadgeModel()
    if not control:canOperateBadge(badgeUuid) then
        return
    end

    local params = {{"badgeUuid", CCString:create(badgeUuid)}}
    utils.requestServer('heroBadge.upStar', params, nil, function ( tbl )
        model:dealUpStar(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnUpStar, tbl)
	end )
end

--[[
    信物锁定/解锁    如果当前是锁定状态，则解锁；如果是解锁状态，则进行锁定。
heroBadge.lock
参数:
	badgeUuid|string|信物唯一id
返回:
　　 uuid|string|信物唯一id
    lock|int|是否被锁定（0,未锁定;1,已锁定）

]]
function HeroBadgeCmd:reqLock(badgeUuid, callback)
    local params = {{"badgeUuid", CCString:create(badgeUuid)}}
    utils.requestServer('heroBadge.lock', params, nil, function ( tbl )
        tbl.badgeUuid = badgeIdList
        local model = HeroBadgeController:getInstance():getBadgeModel()
        model:dealLock(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnLock, tbl)
        if callback then
            callback(tbl)
        end
	end )
end

--[[
    信物分解
heroBadge.break
参数:
	badgeIdList|array|分解的信物列表
		string|信物唯一id
返回:
　　　badgeIdList|array|真正分解的信物列表
		string|信物唯一id
      reward|array|获得的道具列表

]]
function HeroBadgeCmd:reqBreak(badgeIdList)
    local params = {}
    local idArray = CCArray:create()
    for i,v in ipairs(badgeIdList) do
        idArray:addObject(CCString:create(v))
    end
    table.insert(params, {'badgeIdList', idArray})
    utils.requestServer('heroBadge.break', params, nil, function ( tbl )
        local model = HeroBadgeController:getInstance():getBadgeModel()
        model:dealBreak(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnBreak, tbl)

        --界面
        local FTRewardView = Drequire('game.formationTrain.common.FTRewardView')
        local view = FTRewardView:create(tbl.reward)
        PopupViewController:addPopupView(view)
	end )
end

--[[
    获得信物抽卡池的信息
heroBadge.getPoolInfo
参数:
	
返回:
　　　poolInfo|array|抽卡池的信息
             gachaPanelId|String|hero_badge_gacha_panel的id
             startTime|long|开始时间戳    毫秒
             endTime|long|结束时间戳     毫秒
]]
function HeroBadgeCmd:reqGetPoolInfo()
    utils.requestServer('heroBadge.getPoolInfo', nil, nil, function ( tbl )
        local model = HeroBadgeController:getInstance():getBadgeModel()
        model:dealgetPoolInfo(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnGetPoolInfo, tbl)
	end )
end

--[[
    信物抽取
heroBadge.draw
参数:
	gachaPanelId|String|hero_badge_gacha_panel的id
     num|int|抽奖次数
返回:
　　　reward|array|获得的道具列表


]]
function HeroBadgeCmd:reqDraw(gachaPanelId, num)
    if HeroBadgeController:getInstance():checkBagFull() then
        -- 背包容量
        return
    end

    local params = {{'gachaPanelId', CCString:create(gachaPanelId)}, {'num', CCInteger:create(tonumber(num))}}
    utils.requestServer('heroBadge.draw', params, nil, function ( tbl )
        tbl.gachaPanelId = gachaPanelId
        local model = HeroBadgeController:getInstance():getBadgeModel()
        model:dealDraw(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnDraw, tbl)
	end )
end

--[[
    属性升级
    命令：heroBadge.upgradeAtt
params:
    (String) badgeUuid
    (String) attId
return:
    (String) att
]]
function HeroBadgeCmd:reqUpgradeAtt(badgeUuid, attId)
    local params = {{'badgeUuid', CCString:create(badgeUuid)}, {'attId', CCString:create(tonumber(attId))}}
    utils.requestServer('heroBadge.upgradeAtt', params, nil, function ( tbl )
        tbl.badgeUuid = badgeUuid
        tbl.attId = attId
        local model = HeroBadgeController:getInstance():getBadgeModel()
        model:dealUpgradeAtt(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnUpgradeAtt, tbl)
	end )
end

--[[
    属性重塑
    heroBadge.reforge
参数
(String) badgeUuid
(String) attId
(String) costBadge uuid;uuid 消耗的信物Id
返回
costBadge
reforge 原属性id；变化之后的属性id；变化之后的属性值|原属性id；变化之后的属性id；变化之后的属性值
]]
function HeroBadgeCmd:reqReforge(badgeUuid, attId, costBadge)
    local params = {
        {'badgeUuid', CCString:create(badgeUuid)}, 
        {'attId', CCString:create(attId)},
        {'costBadge', CCString:create(costBadge)}
    }
    utils.requestServer('heroBadge.reforge', params, nil, function ( tbl )
        tbl.badgeUuid = badgeUuid
        tbl.attId = attId
        tbl.costBadge = costBadge
        local model = HeroBadgeController:getInstance():getBadgeModel()
        model:dealReforge(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnReforge, tbl)
	end )
end

--[[
    heroBadge.reforgeSave
(String) badgeUuid
(String) attId
返回
reforge
effect |string|   格式: 属性id;属性值|属性id;属性值
]]
function HeroBadgeCmd:reqReforgeSave(badgeUuid, attId)
    local params = {
        {'badgeUuid', CCString:create(badgeUuid)}, 
        {'attId', CCString:create(attId)}
    }
    utils.requestServer('heroBadge.reforgeSave', params, nil, function ( tbl )
        tbl.badgeUuid = badgeUuid
        tbl.attId = attId
        local model = HeroBadgeController:getInstance():getBadgeModel()
        model:dealReforgeSave(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnReforgeSave, tbl)
	end )
end

--------------------信物之魂---------------------
--[[
    背包
    heroBadgeGem.info
    参数：无
    返回
    allHeroBadgeGemArray背包信息
        obj
    stovent_idString炉子里的信物之魂id 没有为空字符串
]]
function HeroBadgeCmd:reqGemInfo()
    utils.requestServer('heroBadgeGem.info', nil, nil, function ( tbl )
        local model = HeroBadgeController:getInstance():getBadgeGemModel()
        model:parse(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeGemOnInfo, tbl)
	end )
end
--[[
    加入炉子
    - 协议名：heroBadgeGem.addStove

- 入参：
  | uuid | String | 背包中唯一id |

- 返参：
  | isAdd | boolean | true 成功加入 |
]]
function HeroBadgeCmd:reqGemAddStove(uuid)
    utils.requestServer('heroBadgeGem.addStove', {{"uuid", uuid}}, nil, function ( tbl )
        local model = HeroBadgeController:getInstance():getBadgeGemModel()
        tbl.uuid = uuid
        model:dealAddStove(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeGemOnAddStove, tbl)
	end )
end
--[[
    淬炼
    - 协议名：heroBadgeGem.refine

- 入参：
  | uuid | String | 背包中唯一id |

- 返参：
  | type         | int   | 结果类型 0摧毁1孵化2晋升3蜕变 |
  | changeInfo   | Array | 
]]
function HeroBadgeCmd:reqGemRefine(uuid)
    utils.requestServer('heroBadgeGem.refine', {{"uuid", uuid}}, nil, function ( tbl )
        local model = HeroBadgeController:getInstance():getBadgeGemModel()
        tbl.uuid = uuid
        model:dealRefine(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeGemOnRefine, tbl)
	end )
end
--[[
    #### 退阶

- 协议名：heroBadgeGem.back
- 入参：
  | uuid | String | 背包中唯一id |

- 返参：
  | newHeroBadgeGem | Array | 生成的信物之魂集合 |
]]
function HeroBadgeCmd:reqGemRefine(uuid)
    utils.requestServer('heroBadgeGem.back', {{"uuid", uuid}}, nil, function ( tbl )
        local model = HeroBadgeController:getInstance():getBadgeGemModel()
        tbl.uuid = uuid
        model:dealBack(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeGemOnBack, tbl)
	end )
end

return HeroBadgeCmd