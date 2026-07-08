
local CiviMiracleAddUnders = class("CiviMiracleAddUnders", function (  )
    return cc.Layer:create()
end)

function CiviMiracleAddUnders:ctor(cityInfo,luaMap )
    if CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracle_face") then
        local buildConfigId = atoi(luaMap.configId) + 1
        local pic_order = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_building", tostring(buildConfigId), "pic_order")
        local cVector = splitString(pic_order, "|")
        local castleId = cVector[atoi(luaMap.state) + 1]
        local addPic = CCCommonUtilsForLua:call("getPropByIdGroup", "worldcastle", castleId, "addPic")
        local picParam = splitString(addPic, ":")
        --dump(picParam, "picParam")
        local icon = picParam[1] .. ".png"
        local pos = splitString(picParam[2], ",")
        local spr = CCLoadSprite:call("createSprite", icon)
        spr:setPosition(atoi(pos[1]), atoi(pos[2]))
        spr:setAnchorPoint(ccp(0.5, 0.5))
        self:addChild(spr)

    else
        local spr = CCLoadSprite:call("createSprite", "1800.png")
        spr:setPositionY(150)
        self:addChild(spr)
    end
end

function addCiviMiracleUnders( index )
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.tile_civi_miracle then
        return nil
    end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = CiviMiracleAddUnders.new(cityInfo,luaMap )
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)


    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        
        local buildConfigId = atoi(luaMap.configId) + 1
        local buildName = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_building", tostring(buildConfigId), "name")

        local nameBgPic = "name_bg.png"
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(cc.p(0, 0))
        nameBg:setScale(1.2)
        under:addChild(nameBg)

        local nameStr = getLang(buildName)
        local state = atoi(luaMap.state)
        if state == AAreaState.Astate_Building then
            nameStr = nameStr .. "(" .. getLang("115305") .. ")"
        elseif state == AAreaState.Astate_BeforeBuild then
            nameStr = nameStr .. "(" .. getLang("115306") .. ")"
        elseif state == AAreaState.Astate_Donate then
            nameStr = nameStr .. "(" .. getLang("115306") .. ")"
        end 

        local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 20, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y )
        ret:addObject(nameLabel)
    end

    local playerInfo = GlobalData:call("shared"):getProperty('playerInfo')
    local allianceInfo = playerInfo:getProperty('allianceInfo')
    local areaAid = cityInfo:getProperty("m_aArea_id")

    local isMyAlliance = false
    if areaAid ~= "" and areaAid == allianceInfo:getProperty("uid") then
        isMyAlliance = true
    end
    world:call("initAAreaBlankInfo", index, atoi(luaMap.range), isMyAlliance)

    --联盟奇迹保卫战添加信息
    if isMyAlliance and DataController.CiviMiracleDefenceController:getStage() == CiviMiracleConstData.StageType.Defence then
        local node = cc.Node:create()
        under:addChild(node)
        local dict = CCDictionary:create()
        dict:setObject(node,"parentNode")
        DataController.CiviMiracleDefenceController:attachBuildInfoNode(dict)
    end

    return ret

end

return CiviMiracleAddUnders