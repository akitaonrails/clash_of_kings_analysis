local KingdomTransPortalUnders = class("KingdomTransPortalUnders", function (  )
    return cc.Layer:create()
end)

function KingdomTransPortalUnders:ctor(cityInfo)
    CCLoadSprite:call("loadDynamicResourceByName", "HeroMainTheme_face")
    local node = cc.Node:create()
    self:addChild(node)
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = ""
    local atlas = ""
    local sf = CCLoadSprite:call("getSF","kingdom_chuansongmen.png")
    if sf then            
        local spr = CCLoadSprite:createSprite("kingdom_chuansongmen.png")
        node:addChild(spr)
        json = dpath .. "skinparticle/heroActPortal.json"
        atlas = dpath .. "sk_heroActPortal.atlas"
        node:setPosition(ccp(0,200))
    else      
        --备用  
        local spr = CCLoadSprite:createSprite("1706.png")
        node:addChild(spr)
        node:setPosition(ccp(0,150))
    end        

    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "animation", true)
			animationObj:setPosition(cc.p(-50,46))
            node:addChild(animationObj)
        end
    end
       
end

function addKingdomTransPortalUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.kingdomTransPortal then 
        dump(cityInfo:getProperty("luaType"),"hxq addKingdomTransPortalUnders is ")       
        return nil
    end
    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
    local under = KingdomTransPortalUnders.new(cityInfo )
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)    
    return ret
end

return KingdomTransPortalUnders