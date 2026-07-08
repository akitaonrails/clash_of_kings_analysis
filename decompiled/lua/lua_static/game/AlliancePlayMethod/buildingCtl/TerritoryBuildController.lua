--年夜饭控制类
local TerritoryBuildController = class('TerritoryBuildController')
local instance = nil

function TerritoryBuildController:getInstance()
    if not instance then
        instance = TerritoryBuildController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
    end
    return instance
end

function TerritoryBuildController:purge()
    instance = nil
end

function TerritoryBuildController:ctor()

end

function TerritoryBuildController:reqData()
  
end

--[[
    放置建筑
    uid 联盟领地uid
    point 坐标
]]
function TerritoryBuildController:reqVillageCreate(idx,uid)
    local params = {{"point", CCInteger:create(idx)},{"uid", CCString:create(uid)}}
    utils.requestServer('territory.build.create', params, nil, function ( tbl )
       
	end )
end
-- 拆除
function TerritoryBuildController:reqVillageCancel(idx,uuid)
    local params = {{"point", CCInteger:create(idx)},{"uid", CCString:create(uuid)}}
    utils.requestServer('territory.build.cancel', params, nil, function ( tbl )
        -- 在推送中处理吧
        -- self:cancelDinnerTable()
	end )
end


function TerritoryBuildController:reqNeverlaRanchCreate(idx,uid)
    local params = {{"point", CCInteger:create(idx)},{"uid", CCString:create(uid)}}
    utils.requestServer('territory.famous.city.create', params, nil, function ( tbl )
       
	end )
end
-- 拆除
function TerritoryBuildController:reqNeverlaRanchCancel(idx,uuid)
    local params = {{"point", CCInteger:create(idx)},{"uid", CCString:create(uuid)}}
    utils.requestServer('territory.famous.city.cancel', params, nil, function ( tbl )
        -- 在推送中处理吧
        -- self:cancelDinnerTable()
	end )
end


function TerritoryBuildController:reqBuildCollect(uuid)
    local params = {{"uid", CCString:create(uuid)}}
    utils.requestServer('territory.collect', params, nil, function ( tbl )
        -- 在推送中处理吧
        -- self:cancelDinnerTable()
	end )
end

function TerritoryBuildController:reqStoneCreate(idx,uid)
    local params = {{"point", CCInteger:create(idx)},{"uid", CCString:create(uid)}}
    utils.requestServer('territory.stone.factory.create', params, nil, function ( tbl )
       
	end )
end
-- 拆除
function TerritoryBuildController:reqStoneCancel(idx,uuid)
    local params = {{"point", CCInteger:create(idx)},{"uid", CCString:create(uuid)}}
    utils.requestServer('territory.stone.factory.cancel', params, nil, function ( tbl )

	end )
end

function TerritoryBuildController:getCityVillageInfo(idx)
    
end 

function TerritoryBuildController:getCityType(idx)
    local info = WorldController:call("getCityInfoByIndex", idx)   
    return info:getProperty("luaType")
end 
function TerritoryBuildController:reqBuildCancel(idx,uuid)
     
   
    local cityType = self:getCityType(idx)
    
    if  cityType == WorldCityType.TERRITORY_RESOURECE_BUILD then 
        self:reqVillageCancel(idx,uuid)
    elseif cityType == WorldCityType.TERRITORY_RESOURECE_STONE then 
       self:reqStoneCancel(idx,uuid)
    elseif cityType == WorldCityType.TERRITORY_NEVERLAND_RANCH then 
       self:reqNeverlaRanchCancel(idx,uuid)
    end 
end
-- ret:initWithName("territory.collect")
-- ret:putParam("uid", CCString:create(uid))

-- --更新
-- function TerritoryBuildController:reqDinnerTableUpdate(idx)
--     local params = {{"point", CCInteger:create(idx)}}
--     utils.requestServer('territory.dinnertable.update', params, nil, function ( tbl )
--         self:createDinnerTable()
-- 	end )
-- end

--push
function TerritoryBuildController:pushVillage(tbl, key)
   

   

  

    if key == 'create' then
        -- 创建
       -- self:createDinnerTable()
       --WorldMapView:call("doAllianceArea", 1, tonumber(tbl.tid),tbl.aaid,tonumber(tbl.lt),tonumber(AAreaState.Astate_BeforeBuild),1,1)
    -- WorldMapView:call("doAllianceArea", 1, tonumber(tbl.tid))
    elseif key == 'update' then

        local cityInfo = WorldController:call("getCityInfoByIndex", tonumber(tbl.pointId))
        if not cityInfo then return end 
        local m_allianceVillageInfo  = cityInfo:getProperty("m_allianceVillageInfo") 
     
        if not m_allianceVillageInfo then return end 
        
        m_allianceVillageInfo:setProperty("state",tonumber(tbl.stat))
        m_allianceVillageInfo:setProperty("defence",tonumber(tbl.curDef))
        m_allianceVillageInfo:setProperty("startTime",tonumber(tbl.startTime)/1000)
        m_allianceVillageInfo:setProperty("updateTime",tonumber(tbl.updateTime)/1000)
        m_allianceVillageInfo:setProperty("buildSpeed",tonumber(tbl.buildingSpd)*1000)
      
        -- 更新
         self:updateVillage(tbl)
    elseif key == 'cancel' then
        -- 取消
      --  self:cancelDinnerTable(tbl.pointId)
       self:cancelBuidTable(tbl.pointId)
    end
end


function TerritoryBuildController:pushNeverlaRanch(tbl, key)
   

   

  

    if key == 'create' then
        -- 创建
       -- self:createDinnerTable()
       --WorldMapView:call("doAllianceArea", 1, tonumber(tbl.tid),tbl.aaid,tonumber(tbl.lt),tonumber(AAreaState.Astate_BeforeBuild),1,1)
    -- WorldMapView:call("doAllianceArea", 1, tonumber(tbl.tid))
    elseif key == 'update' then

        local cityInfo = WorldController:call("getCityInfoByIndex", tonumber(tbl.pointId))
        if not cityInfo then return end 
        local m_allianceVillageInfo  = cityInfo:getProperty("m_allianceVillageInfo") 
     
        if not m_allianceVillageInfo then return end 
        
        m_allianceVillageInfo:setProperty("state",tonumber(tbl.stat))
        m_allianceVillageInfo:setProperty("defence",tonumber(tbl.curDef))
        m_allianceVillageInfo:setProperty("startTime",tonumber(tbl.startTime)/1000)
        m_allianceVillageInfo:setProperty("updateTime",tonumber(tbl.updateTime)/1000)
        m_allianceVillageInfo:setProperty("buildSpeed",tonumber(tbl.buildingSpd)*1000)
      
        -- 更新
         self:updateVillage(tbl)
    elseif key == 'cancel' then
        -- 取消
      --  self:cancelDinnerTable(tbl.pointId)
       self:cancelBuidTable(tbl.pointId)
    end
end

function TerritoryBuildController:cancelBuidTable(index)
    --刷新副点
    index = tonumber(index)
    local _current_tile_count_x = WorldController:call("getInstance"):getProperty("_current_tile_count_x")
    local index1 = index-1
    local index2 = index-_current_tile_count_x-1
    local index3 = index-_current_tile_count_x
    local points = {index1, index2, index3}
    for i, v in ipairs(points) do
        local cityInfo = WorldController:call("getCityInfoByIndex", v)
        if cityInfo then
            cityInfo:setProperty('cityType', WorldCityType.OriginTile)
            cityInfo:setProperty('parentCityIndex', -1)
        end
    end
    
end

function TerritoryBuildController:pushStone(tbl, key)
    local cityInfo = WorldController:call("getCityInfoByIndex", tonumber(tbl.pointId))

    if not cityInfo then return end 

     local m_allianceVillageInfo  = cityInfo:getProperty("m_allianceVillageInfo") 
     
     if not m_allianceVillageInfo then return end 

    if key == 'create' then
        -- 创建
       -- self:createDinnerTable()
    elseif key == 'update' then
        
        m_allianceVillageInfo:setProperty("state",tonumber(tbl.stat))
        m_allianceVillageInfo:setProperty("defence",tonumber(tbl.curDef))
        m_allianceVillageInfo:setProperty("startTime",tonumber(tbl.startTime)/1000)
        m_allianceVillageInfo:setProperty("updateTime",tonumber(tbl.updateTime)/1000)
        m_allianceVillageInfo:setProperty("buildSpeed",tonumber(tbl.buildingSpd)*1000)
      
        -- 更新
         self:updateVillage(tbl)
    elseif key == 'cancel' then
        -- 取消
      --  self:cancelDinnerTable(tbl.pointId)
    end
end

function TerritoryBuildController:updateVillage(tbl)
    
    if tbl.uuid and tbl.uuid ~= "" then 
        local info = WorldController:call("getWorldMarchInfoByUuid",  tbl.uuid)
        if (info  and info:getProperty("ownerType") == PlayerType.PlayerSelf and  info:getProperty("stateType") == MarchStateType.StateOccupy) then
            info:setProperty("territoryStat",tonumber(tbl.stat))
            info:setProperty("territoryFinishTime",tonumber(tbl.updateTime))
            info:setProperty("territoryStartTime",tonumber(tbl.startTime))
            local uuid = info:getProperty("uuid")
            QueueController:call("getInstance"):call("addMarchQueueInfo",uuid)
        end
    end 

end 
--[[
    行军
    world.march
]]
function TerritoryBuildController:reqWorldMarch(index, marchType, res)
    local key = index .. '1021' .. ((marchType + 1) * 1000) .. 'wNSc5Mm8YwiOhAab'
    local md5Key = c_calculateMd5(key)
    local params = {
        {'point', CCInteger:create(atoi(index))},
        {'type', CCInteger:create(atoi(marchType))},
        {'marchKey', CCString:create(md5Key)}
    }
    if res then
        table.insert(params, {'res', res})
    end
    utils.requestServer('world.march', params, nil, function ( tbl )
        --deal nothing
	end )
end

--兼容低版本
function TerritoryBuildController:reqDonate(res)
    local params = {
        {'res', res}
    }
    utils.requestServer('nyd.donate', params, nil, function ( tbl )
        --164116=捐献成功！
        LuaController:flyHint("", "", getLang("164116"))
        gNotifierCenter:trigger(Events.NewYearDinnerOnDonate, tbl)
	end )
end
function TerritoryBuildController:reqEatDinner()
    local params = nil
    utils.requestServer('nyd.eatDinner', params, nil, function ( tbl )
        --101275=奖励通过邮件发送
        LuaController:flyHint("", "", getLang("101275"))
        gNotifierCenter:trigger(Events.NewYearDinnerOnEatDinner, tbl)
	end )
end
---------request end-------

return TerritoryBuildController