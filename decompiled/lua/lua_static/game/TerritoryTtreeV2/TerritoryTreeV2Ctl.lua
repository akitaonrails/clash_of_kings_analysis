--联盟玩法控制类 主要用于联盟玩法建筑相关的 地图显示，建筑数据处理等
local TerritoryTreeV2Ctl = class('TerritoryTreeV2Ctl')

local TREENAME = {
    ["1"] =  "52660601", --树苗
    ["2"] =  "52660602",  -- 中年树
    ["3"] =  "52660603",  --参天大叔
}

local TREESTATE = {
    ["1"] =  "52660608",  --健康
    ["6"] =  "52660609", --生病
    ["8"] =  "52660610", --枯萎
    ["10"] =  "52660611", --枯萎
}

TerritoryTreeV2Ctl.TREE_STATE_TYPE = {
    TREE_HEALTH = "1", --健康
    TREE_WITHERED = "6", --凋零
    TREE_DEATH = "8", --死亡
}
local instance

function TerritoryTreeV2Ctl.getInstance()
    if not instance then 
        instance = TerritoryTreeV2Ctl.new() 
    end
    return instance
end

function TerritoryTreeV2Ctl:ctor() -- 这里需要读取表
     self.treeTableId = 461700
     self.treeBuff = {}
     self.updateTime = 0
end


function TerritoryTreeV2Ctl:getTreeName(level) -- 这里需要读取表
    
    return getLang(TREENAME[tostring(level)])
end

function TerritoryTreeV2Ctl:getTreeStats(stats) -- 这里需要读取表
    local _stats  = (tonumber(stats) == 5) and 1 or stats
    return getLang(TREESTATE[tostring(_stats)])
end
function TerritoryTreeV2Ctl:getBulidConfig(buildId) -- 这里需要读取表
    
    if not self.buildXml then 
        self.buildXml =  CCCommonUtilsForLua:getGroupByKey("alliance_building")
    end   

    return self.buildXml[buildId]
end

function TerritoryTreeV2Ctl:getTreePic(level,stats) -- 这里需要读取表
    local nowLevel = math.min(tonumber(level),3)
    nowLevel = math.max(1,nowLevel)
    
    local nowStats = (stats == 5) and 1 or stats

    local path = "territory_tree_v2_"..nowLevel.."_"..nowStats..".png"
    local sp = CCLoadSprite:createSprite(path)
    return sp
end

function TerritoryTreeV2Ctl:getBuffConfig() -- 这里需要读取表

    --if not self.buffConfig then 
        local buffXml =  CCCommonUtilsForLua:getGroupByKey("alliance_tree_v2_buff")
        self.buffConfig = {}
        for _ ,value in pairs(buffXml) do 

            local key = value.tree_stat
            local  buff = {}
            local buffArr = string.split(value.effects,";")
            local valueArr = string.split(value.value,";")
             
            local vBuff =  DataController.LuaEffectController:getEffectFormatStr(buffArr[1],valueArr[1])
            
            if not self.buffConfig[key] then 
                self.buffConfig[key] = {}
                self.buffConfig[key].buffList = {}
            end 
            
            buff.name = value.des 
            buff.value = vBuff
            buff.numValue = valueArr[1]
            buff.id  = buffArr[1]
            self.buffConfig[key].buffList[#self.buffConfig[key].buffList+1] = buff
        end 
    --end   
    
    return self.buffConfig
end 


function TerritoryTreeV2Ctl:getResCurrency(type) -- 这里包装一下
    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    local _resCurrency = 0
    _resCurrency = AllianceManager:call("getInstance"):call("getAllianceCurrentCntForLua",tonumber(type))
    -- if type == WorldResourceType.Sandstone then
    --     _resCurrency  = resourceInfo:getProperty("sandstone")
    -- elseif type == WorldResourceType.Carbite then
    --     _resCurrency  = resourceInfo:getProperty("carbite")
    -- elseif type == WorldResourceType.Marble then
    --     s_resCurrency  = resourceInfo:getProperty("marble")
    -- elseif type == WorldResourceType.Granite then
    --     _resCurrency = resourceInfo:getProperty("granite")
    -- elseif type == WorldResourceType.Limestone then
    --     _resCurrency = resourceInfo:getProperty("limestone")
    -- else
    --     _resCurrency = CCCommonUtilsForLua:call("getCurResourceByType", type)
    -- end 
  
    return tonumber(_resCurrency)
end 



function TerritoryTreeV2Ctl:getMaterialList(buildId)

    local buildConfig = self:getBulidConfig(buildId)
    return self:getBaseMaterialList(buildConfig["material"])
end 

function TerritoryTreeV2Ctl:getBaseMaterialList(res)
    local reList = {}
    local isUpdate = true
    if res and res~="" then 
        local tmpArr = string.split(res,"|")
        for _,k in pairs(tmpArr) do
            local value = string.split(k,";")
            local data = {}
            data.type = value[1]
            data.limit = value[2]
            data.currency = self:getResCurrency(tonumber(data.type))
            data.enought =  data.currency  >=  tonumber(data.limit)
            isUpdate = isUpdate and data.enought
            reList[#reList+1] = data
        end
    end  
    return reList,isUpdate

end 

function TerritoryTreeV2Ctl:getDataConfig(key)

    return  CCCommonUtilsForLua:call("getPropByIdGroup", "data_config",  "territory_tree_v2_config",key)

end 

function TerritoryTreeV2Ctl:getCreatBuildConfig()  --获得放置限制
   
    if not self.treeConfig then
        self.treeConfig = {}
        self.treeConfig.tPNum = tonumber(self:getDataConfig("k1"))  --联盟人数
        self.treeConfig.tFNum = tonumber(self:getDataConfig("k2"))   --总战力
        self.treeConfig.res = self:getDataConfig("k3")
        self.treeConfig.maxLevel = tonumber(self:getDataConfig("k4")) 
    end 

    return  self.treeConfig
end 


function TerritoryTreeV2Ctl:getTreeDonateConfig()  --获得放置限制
   
    if not self.treeDonateConfig then
        self.treeDonateConfig =  CCCommonUtilsForLua:getGroupByKey("alliance_tree_v2_health_val_donate")
    end 
   -- self.treeConfig.resList,self.treeConfig.resList = self:getBaseMaterialList(self.treeConfig.res)
    return self.treeDonateConfig
end 

function TerritoryTreeV2Ctl:getTreeStateConfig()  --获得放置限制
   
    if not self.treeStateConfig then
        self.treeStateConfig = {}
        local _sundry =  CCCommonUtilsForLua:getGroupByKey("alliance_tree_v2_sundry")
        for _,value in pairs(_sundry) do 
           local  data = {}
           data.statsList = {}

           local statsArr  =  string.split(value.stats,"|")
           local statsValueArr = string.split(value.effect_income,"|")
            
           for index = 1,#statsArr do 
              data.statsList[statsArr[index]] = statsValueArr[index]
           end 

           data.vitalityUpdateTime = tonumber(value.para1) 
           data.vitalitySpeed =  tonumber(value.para2)
           data.witheredTime = tonumber(value.para3)
           data.deathTime = tonumber(value.para4)
           data.rehabilitationTime = tonumber(value.para5)
          
           if  value.para6 and value.para6 ~= "" then 
            data.healthTime = tonumber(value.para6)
           else 
            data.healthTime =  24* 60*60 * 3
           end 
          
           self.treeStateConfig[value.tree_stat] = data
        end 
    end 
   return self.treeStateConfig
end 


function TerritoryTreeV2Ctl:reqTerritoryTreeCreate(idx)
    local params = {{"point", CCInteger:create(idx)}}
    utils.requestServer('territory.tree.create.v2', params, nil, function ( tbl )
	end )
end
-- 移动
function TerritoryTreeV2Ctl:reqTerritoryTreeMove(idx)
    local params = {{"point", CCInteger:create(idx)}}
    utils.requestServer('territory.tree.move.v2', params, nil, function ( tbl )
	end )
end


function TerritoryTreeV2Ctl:reqTerritoryTreeDone(params)
    --local _params = {{"point", CCInteger:create(idx)}}
    
    local  str = ""

    for key, obj in pairs(params) do
        -- body
        if obj.curNum > 0 then 
            str = str..key..";"..obj.curNum.."|"
        end 
        
    end
   
    if  str == "" then 
        return
    end 
    str = string.sub(str, 1, #str -1)

    local _params = {{"items", CCString:create(str)}}

    utils.requestServer('donate.tree.item.v2', _params, nil, function ( tbl )
        gNotifierCenter:trigger("donate_tree_sucss",tbl)
	end )
end

function TerritoryTreeV2Ctl:reqTerritoryTreeLevelUp(idx)
    local params = {{"point", CCInteger:create(idx)}}
    utils.requestServer('territory.tree.v2.levelup', params, nil, function ( tbl )
        gNotifierCenter:trigger("level_tree_sucss",tbl)
        local dic1 = CCDictionary:create()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("175777"))
        CCSafeNotificationCenter:postNotification("al.territory.upgrade.databack", dic1)
      --  WorldMapView:call("updateWorldMap")
	end )
end


function TerritoryTreeV2Ctl:reqTerritoryTreeDetail()
    local params = {}
    utils.requestServer('territory.tree.detail.v2', params, nil, function ( tbl )
        gNotifierCenter:trigger("update_tree_view",tbl)
	end )
end

-- 删除建筑
function TerritoryTreeV2Ctl:cancelDinnerTable(index)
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


function TerritoryTreeV2Ctl:pushTerritoryTree(tbl, key)
     
    local oldIndex =  AllianceManager:call("getInstance"):call("getAllianceTreePoint")
    if tbl.point then
        AllianceManager:call("getInstance"):call("setAllianceTreePoint",tonumber(tbl.point))
    end 
     
    if tbl.level then
        AllianceManager:call("getInstance"):call("setAllianceTreeLevel",tonumber(tbl.level))
    end

    if tbl.state then
        AllianceManager:call("getInstance"):call("setAllianceTreeState",tonumber(tbl.state))
    end
     

    if tbl.hasTree ~= nil and tbl.hasTree ~= "" then
        AllianceManager:call("getInstance"):call("setHaveAllianceTree",tbl.hasTree == "1")
        AllianceManager:call("getInstance"):call("setAllianceTreeOpen",tbl.hasTree == "1")
    end

    if tbl.vatality then
        AllianceManager:call("getInstance"):call("setAllianceTreeVatality",tonumber(tbl.vatality))
    end

    if tbl.convertMark then
        AllianceManager:call("getInstance"):call("setAllianceTreeConvertMark",tbl.convertMark == "1" )
    end
    if key == 'create' then  
      


    elseif key == 'update' then
        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            WorldMapView:call("updateWorldMap")
        end
    elseif key == 'cancel' then
        if batchNode and oldIndex then 
            WorldMapView:call("delUnderNodeForLua",oldIndex)  
            batchNode:removeChildByTag(oldIndex)
        end 
  
        self:cancelDinnerTable(oldIndex)

        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then

            WorldMapView:call("updateWorldMap")
        end
    elseif key == 'move' then   
       
        local newIndex =  AllianceManager:call("getInstance"):call("getAllianceTreePoint")

        if oldIndex ~= newIndex then 
          
            if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then

                local typeName = tolua.type(batchNode)
                if batchNode and oldIndex and "cc.Node" == typeName then 
                    WorldMapView:call("delUnderNodeForLua",oldIndex)  
                    batchNode:removeChildByTag(oldIndex)
                end 
        
                self:cancelDinnerTable(oldIndex)
            end 

        end 
        
        self.treeBuff =  tbl.buf
        self.updateTime = tbl.updateTime
         
        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            WorldMapView:call("updateWorldMap")
        end

        
        
    end

    local dic1 = CCDictionary:create()
    CCSafeNotificationCenter:postNotification("al.territory.upgrade.databack", dic1)
end


return TerritoryTreeV2Ctl