local SBFSmallResourceAddUnders = class("SBFSmallResourceAddUnders", cc.Layer)
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
   
function SBFSmallResourceAddUnders:ctor(cityInfo,luaMap,index)
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")	
    local pic =  "sky_smallLode" 
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(pic..".png")
    if frame then
        local icon = cc.Sprite:createWithSpriteFrame(frame)
        self:addChild(icon)
    end
    
    self:rushCampSign(luaMap,index)
    -- if luaMap.sky_can_fight == "0" then 
    --     local project = SkyBattlefieldController:addProtect(ccp(0,0),9990)
    --     project:setScale(1.1)
    --     self:addChild(project)  
    -- end 
end

function SBFSmallResourceAddUnders:rushCampSign(luaMap,index)

	
    local myCampId = tonumber(SkyBattlefieldController.myCampId) 
    --如果还没有被占领 那默认为自己阵营
    local buildCampId =  SkyBattlefieldController:getBuildCampId(luaMap)
    
    local isMy =  WorldController:call("isHasMyMarchAtIndex", index)

    local  selfUid = utils.getSelfUid()
	local _occupyIcon = nil
	if isMy then
		_occupyIcon = CCLoadSprite:call("createSprite", "world_occupy_self.png")
	else
        if buildCampId ~= -1  and myCampId == buildCampId then
		_occupyIcon = CCLoadSprite:call("createSprite", "world_occupy_alliance.png")
	    elseif  buildCampId ~= -1 and myCampId ~= buildCampId then 
		_occupyIcon = CCLoadSprite:call("createSprite", "world_occupy_other.png")
        end 
	end
	
	if _occupyIcon then
		_occupyIcon:setScale(0.8)
		_occupyIcon:setPositionY(150)
		self:addChild(_occupyIcon)
	end
end

function addSBFSmallResourceAddUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SKY_RESOURCE then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")
    -- dump(luaMap, "addSBFSmallResourceAddUnders")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SBFSmallResourceAddUnders.new(cityInfo,luaMap,index)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y + 50))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    --添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBgPic = "name_bg.png"
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(cc.p(0, - 100))
        nameBg:setScaleX(1.2)
        under:addChild(nameBg)

        local index = atoi(luaMap.index)
        local name = getLang("52661121")
        -- local nameStr = getLang("650179", luaMap.htname)
        local nameLabel = cc.Label:createWithSystemFont(name, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - 50)
        ret:addObject(nameLabel)
    end

    return ret
end

return SBFSmallResourceAddUnders