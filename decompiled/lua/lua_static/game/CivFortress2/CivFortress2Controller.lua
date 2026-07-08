--[[
    文明堡垒分城控制类
    2018.9.11   Awen
]] 

local CivFortress2Controller = class("CivFortress2Controller")
------------------------------------------------------
-- 收集
local CivFortress2GatherCmd = class("CivFortress2GatherCmd", LuaCommandBase)
function CivFortress2GatherCmd.req(uuid)
    local ret = CivFortress2GatherCmd.new()
    ret:initWithName("civilizationCastle.collect")
    ret.v_uuid = uuid
    ret:putParam("uuid", CCString:create(uuid))
    ret:send()
end

function CivFortress2GatherCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    CivFortress2Controller:ackGather( tbl, self.v_uuid )
    return true
end

-- 一键收集
local CivFortress2OneKeyGatherCmd = class("CivFortress2OneKeyGatherCmd", LuaCommandBase)
function CivFortress2OneKeyGatherCmd.req()
    local ret = CivFortress2OneKeyGatherCmd.new()
    ret:initWithName("civilizationCastle.oneKeyCollect")
    ret:send()
end

function CivFortress2OneKeyGatherCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    CivFortress2Controller:ackOneKeyGather( tbl )
    return true
end

-- 获取指定人的堡垒信息
local CivFortress2GetInfo = class("CivFortress2GetInfo", LuaCommandBase)
function CivFortress2GetInfo.req(targetUid, serverId)
    local ret = CivFortress2GetInfo.new()
    ret:initWithName("civilizationCastle.info2")
    ret:putParam("targetUid", CCString:create(targetUid))
    ret:putParam("serverId", CCString:create(serverId))
    ret:send()
end

function CivFortress2GetInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    CivFortress2Controller:ackCivInfo( dict )
    return true
end

-- 遣返别人的驻守部队
local CivFortressRepatriateCmd = class("CivFortressRepatriateCmd", LuaCommandBase)
function CivFortressRepatriateCmd.req(uuid)
    local ret = CivFortressRepatriateCmd.new()
    ret:initWithName("civilizationCastle.repaHelper")
    ret:putParam("uuid", CCString:create(uuid))    
    ret:send()
end

function CivFortressRepatriateCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    return true
end
------------------------------------------------------
function CivFortress2Controller:fireCommonEvent(newKey, data)
    if newKey == "openMainView" then        --打开建造列表界面
        -- if DynamicResourceController2:call("checkDynamicResource", "CivFortress2_face") then
            CCLoadSprite:call("loadDynamicResourceByName", "CivFortress2_face")
            local view = Drequire("game.CivFortress2.CivFortress2MainView"):create()
            PopupViewController:addPopupInView(view)
        -- else
            --169633=该功能正在下载中，请稍候
			-- LuaController:flyHint("", "", getLang('169633'))
        -- end
    elseif newKey == "openDetailView" then  --打开详情界面
        local view = Drequire("game.CivFortress2.CivFortress2DetailView"):create()
        PopupViewController:addPopupInView(view, false)
    elseif newKey == "resetGatherStamp" then    --重置采集时间戳
        if data then
    	    local data = dictToLuaTable(data)
            self:setResStamp(data.itemId)
        end
    elseif newKey == "isBuildingDestroy" then   --建筑是否能拆除
        if data:objectForKey('pos') then
            local _pos = data:valueForKey('pos'):getCString()
            for k,v in pairs(self:getPositionData()) do
                if v.position == _pos then
                    if v.type == '10' or v.type == '11' then
                        data:setObject(CCString:create('0'), "status")
                    else
                        data:setObject(CCString:create('1'), "status")
                    end
                    break
                end
            end
        end
    end
end 

-- 获取item
function CivFortress2Controller:initConfigData(dict)
    local params = dict:objectForKey("civilization_fortress_extend")
    if params then
        local data = dictToLuaTable(params)
        self.v_intervalForGather = data.k1
    end
end

-- 获取建筑位置数据
function CivFortress2Controller:getPositionData(  )
    if self.v_positionData == nil then
        self.v_positionData = CCCommonUtilsForLua:getGroupByKey("position_2nd")
    end
    return self.v_positionData
end

-- 获取分城建筑ID
function CivFortress2Controller:getBuildingId( buildingKey, position )
    if buildingKey and position then
        return (buildingKey - position) / 100
    end
    return 0
end

-- 获取分城建筑Key
function CivFortress2Controller:getBuildingKey( buildingId, position )
    if buildingId and position then
        return buildingId * 100 + position
    end
    return 0
end

-- 设置资源时间戳
function CivFortress2Controller:setResStamp( itemId, offsetTime )
    if itemId == nil then
        return
    end
    if self.v_resStamp == nil then
        self.v_resStamp = {}
    end

    self.v_resStamp[itemId] = GlobalData:call("getWorldTime") + (tonumber(offsetTime) or 0)
end

-- 获取资源时间戳
function CivFortress2Controller:getResStamp( itemId )
    if itemId == nil then
        return 0
    end
    if self.v_resStamp == nil then
        self.v_resStamp = {}
    end

    if self.v_resStamp[itemId] == nil then
        self.v_resStamp[itemId] = GlobalData:call("getWorldTime")
    end

    return self.v_resStamp[itemId]
end

-- ----------------------------------------------
-- 请求收集
function CivFortress2Controller:reqGather( uuid )
    CivFortress2GatherCmd.req(uuid)
end

function CivFortress2Controller:ackGather( data,uuid )
    local _num = tonumber(data.itemNum) or 0
    if _num <= 0 then
        --E100337=当前没有足够资源可以采集，请稍后再来尝试。
		LuaController:flyHint("", "", getLang('E100337'))
        return
    end
    local _rewards = {}
    table.insert(_rewards, {
        type = "7",
        value = {
            itemId = data.itemId,
            num = tostring(data.itemNum)
        }
    })
    PortActController:call("flyReward", luaToArray(_rewards), false,1)
    CCSafeNotificationCenter:postNotification("CivFortress2MainCell2:hideGather", CCString:create(uuid))

    CCSafeNotificationCenter:postNotification("CivFortressAddUnders:refreshGather",CCString:create(1))
end

-- ----------------------------------------------
-- 请求一键收集
function CivFortress2Controller:reqOneKeyGather(  )
    self.v_resStamp = nil
    CivFortress2OneKeyGatherCmd.req()
end

-- 解析一键收集
function CivFortress2Controller:ackOneKeyGather( data )
    if #data.itemArray < 1 then
        --E100337=当前没有足够资源可以采集，请稍后再来尝试。
		LuaController:flyHint("", "", getLang('E100337'))
        return
    end

    local _rewards = {}
    for i,v in ipairs(data.itemArray) do
        table.insert(_rewards, {
            type = "7",
            value = {
                itemId = v.itemId,
                num = tostring(v.itemNum)
            }
        })
    end
    PortActController:call("flyReward", luaToArray(_rewards), false,1)
    CCSafeNotificationCenter:postNotification("CivFortress2MainCell2:hideGather", CCString:create("all"))
    CCSafeNotificationCenter:postNotification("CivFortressAddUnders:refreshGather",CCString:create(2))
    CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
end

-- 获取指定人的堡垒信息
function CivFortress2Controller:reqCivInfo( targetUid, serverId )
    CivFortress2GetInfo.req(targetUid, serverId)
end

function CivFortress2Controller:ackCivInfo( dict )
    CCSafeNotificationCenter:postNotification("CivFortress2InfoView:getDataBack", dict)
end

-- 设置文明堡垒状态
function CivFortress2Controller:setStatus(dict)
    if dict then
        local data = dictToLuaTable(dict)
        self.v_civStatus = data.status        
        if atoi(self.v_civStatus) == 2 then           
           CCSafeNotificationCenter:postNotification("rob_civ_end",dict) 
        end
    end
end

-- 获取文明堡垒状态
function CivFortress2Controller:getStatus(  )
    local _status = tonumber(self.v_civStatus) or 0
    return _status
end

-- 设置标志重新获取文明堡垒分城数据
function CivFortress2Controller:setReGet( flag )
    self.v_reGetInfo = flag
end

-- 获取标志重新获取文明堡垒分城数据
function CivFortress2Controller:getReGet(  )
    return self.v_reGetInfo
end

function CivFortress2Controller:startScheduler(  )
    self:stopScheduler( )
	self.v_scheduler = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:updateState() end, 1, false)
end

function CivFortress2Controller:stopScheduler(  )
    if self.v_scheduler then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.v_scheduler)
    end	
end

function CivFortress2Controller:updateState(  )
    local biMap = FunBuildController:call("getInstance"):getProperty("curBuildsInfo")
    for k, v in pairs(biMap) do
        local _itemId = v:getProperty("itemId")
        if _itemId then
            if _itemId >= FUN_CIV_BUILD_MAIN_ID then
                local _state = v:getProperty('state')
                local _tmpSt = false
                if _state == FUN_BUILD_CREATE or _state == FUN_BUILD_UPING or _state == FUN_BUILD_DESTROY or _state == FUN_BUILD_INIT then
                    local _curTime = GlobalData:call("getWorldTime")
                    if v:getProperty('updateTime') <= _curTime then
                        if _state == FUN_BUILD_CREATE or _state == FUN_BUILD_INIT then
                            _state = FUN_BUILD_CHANGE
                        elseif _state == FUN_BUILD_DESTROY then
                            _state = FUN_BUILD_DESTROY_END
                        else
                            _state = FUN_BUILD_UPING_END
                        end
                        v:setProperty('state', _state)
                        _tmpSt = true
                    end
                end

                if _state == FUN_BUILD_INIT then    --//可建造状态 转变为 建造中状态
                    _state = FUN_BUILD_CREATE
                    v:setProperty('state', _state)
                end

                if _state == FUN_BUILD_CHANGE or _state == FUN_BUILD_UPING_END then  --建造中状态 转变为 正常状态  |  升级中状态 转变为 正常状态
                    if FunBuildController:call("getInstance"):call("completeUpOrCreate", _itemId, _state == FUN_BUILD_CHANGE) then
                        if _tmpSt then
                            FunBuildController:call("getInstance"):call("startFinish", _itemId)
                        else
                            local _qid = QueueController:call("getInstance"):call("getQueueQidByKey", _itemId)
                            QueueController:call("getInstance"):call("startFinishQueue", _qid, false)
                            FunBuildController:call("getInstance"):call("clearUpBuildingInfo", _itemId)
                        end
                    end
                end

                if _state == FUN_BUILD_CREATE_ERROR or _state == FUN_BUILD_DESTROY_END or _state == FUN_BUILD_CANCEL_CREATE then
                    local _bOK = true
                    if _state == FUN_BUILD_DESTROY_END then
                        _bOK = FunBuildController:call("getInstance"):call("completeDestroy", k)
                        if _bOK then
                            FunBuildController:call("getInstance"):call("startFinish", _itemId)
                        else
                            FunBuildController:call("getInstance"):call("clearUpBuildingInfo", _itemId)
                        end
                    end

                    if v:getProperty('m_cityType') ~= CityType.CityMain then
                        FunBuildController:call("getInstance"):call("clearBuildingInfo", _itemId)
                        GameController:call("getInstance"):call("removeWaitInterface")

                        if _state ~= FUN_BUILD_DESTROY_END then
                            CCSafeNotificationCenter:postNotification("CivFortress2MainView:refresh")
                        end
                    end
                end

            end
        end
    end
end

function CivFortress2Controller:RepatriateArmy(uuid)
    CivFortressRepatriateCmd.req(uuid)
end

-- 获取建筑是否能拆除
function CivFortress2Controller:isBuildingDestroy(pos)
    local status = nil
    for k,v in pairs(self:getPositionData()) do
        if v.position == _pos then
            if v.type == '10' or v.type == '11' then
                status = 0
            else
                status = 1
            end
            break
        end
    end
    return status
end

return CivFortress2Controller
