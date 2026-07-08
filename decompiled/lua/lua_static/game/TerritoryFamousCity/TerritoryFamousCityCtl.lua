--联盟玩法控制类 主要用于联盟玩法建筑相关的 地图显示，建筑数据处理等
local TerritoryFamousCityCtl = class('TerritoryFamousCityCtl')


local instance

function TerritoryFamousCityCtl.getInstance()
    if not instance then 
        instance = TerritoryFamousCityCtl.new() 
    end
    return instance
end

function TerritoryFamousCityCtl:ctor() -- 这里需要读取表
   
end



function TerritoryFamousCityCtl:getBulidConfig(buildId) -- 这里需要读取表
    
    if not self.buildXml then 
        self.buildXml =  CCCommonUtilsForLua:getGroupByKey("alliance_building")
    end   

    return self.buildXml[buildId]
end

-- <ItemSpec id="54107501" effects="1011;1012" value="10;10" des="113808"/>
-- <ItemSpec id="54107502" effects="1013;1014" value="10;10" des="113811"/>
-- <ItemSpec id="54107503" effects="1011;1012" value="20;20" des="113808"/>
-- <ItemSpec id="54107504" effects="1013;1014" value="20;20" des="113811"/>

function TerritoryFamousCityCtl:getBuffConfig() -- 这里需要读取表

    if not self.buffConfig then 
        local buffXml =  CCCommonUtilsForLua:getGroupByKey("alliance_v2_famous_city_buff")
        self.buffConfig = {}
        for _ ,value in pairs(buffXml) do 
            local  buff = {}
            local buffArr = string.split(value.effects,";")
            local valueArr = string.split(value.value,";")
             
            local vBuff =  DataController.LuaEffectController:getEffectFormatStr(buffArr[1],valueArr[1],"%d")
              
            buff.name = value.des 
            buff.value = vBuff
            buff.numValue = valueArr[1]
            buff.id  = buffArr[1]
            buff.sortId = value.id
            self.buffConfig[#self.buffConfig+1] = buff
        end 

        table.sort(self.buffConfig,function(a,b)
             return tonumber(a.sortId) < tonumber(b.sortId)
        end)
    end   
    
    return self.buffConfig
end 


function TerritoryFamousCityCtl:getResCurrency(type) -- 这里包装一下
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


function TerritoryFamousCityCtl:getBaseMaterialList(res)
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

-- CCCommonUtils::getPropByIdGroup("data_config", "territory_v2_famous_city_config", "pic");
--k5 名城资源消耗
--k10 名城外观
--k7 生命树消耗 直接替换
function TerritoryFamousCityCtl:getDataConfig(key)

    return  CCCommonUtilsForLua:call("getPropByIdGroup", "data_config",  "territory_v2_famous_city_config",key)

end 


function TerritoryFamousCityCtl:reqTerritoryFamousCity(pointId)
    local params = {{"point", CCInteger:create(pointId)}}
    utils.requestServer('famouscity.sfq', params, nil, function ( tbl )
        Dprint("reqTerritoryFamousCity")
        gNotifierCenter:trigger("TerritoryFamousCitySuccess")
        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            WorldMapView:call("updateWorldMap")
        end
	end )
end


function TerritoryFamousCityCtl:reqFamousCityChangeName(point,name)

    local _params = {{"point", CCInteger:create(point)},{"name", CCString:create(name)}}
    utils.requestServer('famouscity.changeName', _params, nil, function ( tbl )
      self:reqFamousCityName()
	end )
end

function TerritoryFamousCityCtl:reqFamousCityName()

    local _params = {}
    utils.requestServer('famouscity.custom.name.get',_params, nil, function ( tbl )
        gNotifierCenter:trigger("famouscity_custom_name",tbl)
	end )
end

return TerritoryFamousCityCtl