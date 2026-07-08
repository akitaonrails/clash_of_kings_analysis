-- @Author: yanwei
-- @Date: 2022-02-21 11:27:16
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-21 11:27:16
-- pve 通讯协议
local DungeonCmd = class('DungeonCmd')

-- debug
local debug = false
local function requestServer(protoName,paramArg,localArg,callback,need_wait, failCallback)
    -- 测试
    if debug then
        local timer = nil
        timer = scheduleScriptFunc(nil, function ()
            unscheduleScriptFunc(timer)
            if protoName == 'dungeon.info' then
                callback({})
            elseif protoName == 'dungeon.fight' then
                callback({success = 1})
            else
                Dprint('not find test protoName')
            end
        end)
        
    else
        utils.requestServer(protoName,paramArg,localArg,callback,need_wait, failCallback)
    end
end

function DungeonCmd:create()
    local cmdManage = DungeonCmd.new()
    cmdManage:initView()
    return cmdManage
end

function DungeonCmd:initView()
    
end

function DungeonCmd:reqTest()
    utils.requestServer('dungeon.test', {{"num",CCInteger:create(1)}, {'actId', CCString:create(1)}}, nil, function ( tbl )
        local model = DungeonController:getInstance():getDungeonModel()
        -- gNotifierCenter:trigger(Events.LuckyPlatinumLottery, tbl)
	end )
end

--[[
    1、dungeon.info pve相关数据
参数
	无
返回
	group  字典
		{
			groupId : mainId
			其中
			groupId  string 章节id
			mainId 关卡id
		}
]]
function DungeonCmd:reqInfo()
    local params = nil
    requestServer('dungeon.info', params, nil, function ( tbl )
        local model = DungeonController:getInstance():getDungeonModel()
        model:parse(tbl)
        gNotifierCenter:trigger(Events.DungeonOnInfo, tbl)
	end )
end
--[[
    dungeon.info_type 按类型区分的pve相关数据
]]
function DungeonCmd:reqInfoType(groupType)
    groupType = groupType or 1
    groupType = tonumber(groupType)
    local params = {
        {'type', CCInteger:create(groupType)}
    }
    requestServer('dungeon.info_type', params, nil, function ( tbl )
        local model = DungeonController:getInstance():getDungeonModel()
        model:parse(tbl)
        gNotifierCenter:trigger(Events.DungeonOnInfo, tbl)
	end )
end

--[[
    协议名 事件触发
    dungeon.info_event
参数
    mainId	String	dungeon_main表id
]]
function DungeonCmd:reqInfoEvent(mainId)
    local params = {
        {'mainId', CCString:create(mainId)}
    }
    requestServer('dungeon.info_event', params, nil, function ( tbl )
        local model = DungeonController:getInstance():getDungeonModel()
        tbl.mainId = mainId
        model:parseInfoEvent(tbl)
        gNotifierCenter:trigger(Events.ThemeGuideFightOnInfoEvent, tbl)
	end )
end

--[[
    2、dungeon.fight  战斗
参数
	groupId
	mainId
	success int 1胜利 0失败
    eventSub	String	如果有子事件触发 发来触发的eventid
返回
	success 1胜利 0失败  校验后的真实结果
    rewards 奖励
]]
function DungeonCmd:reqFight(groupId, mainId, success, evtId)
    local params = {
        {"success",CCInteger:create(success)},
        {'groupId', CCString:create(groupId)},
        {'mainId', CCString:create(mainId)},
    }
    if not string.isNilOrEmpty(evtId) then
        table.insert(params, {"eventSub", CCString:create(evtId)})
    end
    requestServer('dungeon.fight', params, nil, function ( tbl )
        tbl.groupId = groupId
        tbl.mainId = mainId
        local model = DungeonController:getInstance():getDungeonModel()
        model:parseFight(tbl)
        gNotifierCenter:trigger(Events.DungeonOnFight, tbl)
	end )
end

return DungeonCmd