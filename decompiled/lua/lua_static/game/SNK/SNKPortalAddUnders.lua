local SNKPortalAddUnders = class("SNKPortalAddUnders", function (  )
    return cc.Layer:create()
end)

function SNKPortalAddUnders:ctor(cityInfo,luaMap )
	if luaMap.configId ~= nil then 
		local resId = luaMap.configId

	    local positionVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("activity_building", resId, "pos"), ";")
	    local type = CCCommonUtilsForLua:getPropByIdGroup("activity_building", resId, "type")
	    if type == "0" then -- 静态图片
            local picName = CCCommonUtilsForLua:getPropByIdGroup("activity_building", resId, "picture") .. ".png"
            CCLoadSprite:call("loadDynamicResourceByName", "monsterLayer")
            local spr = CCLoadSprite:call("createSprite", picName)
            if #positionVec == 3 then 
                spr:setPosition(tonumber(positionVec[1]), tonumber(positionVec[2]))
                spr:setScale(tonumber(positionVec[3]))
            end
            self:addChild(spr)
        elseif type == "1" then -- spine动画
            local utils = cc.FileUtils:getInstance()
            local wpath = utils:getWritablePath()
            local dpath = wpath .. "dresource/"
            local json = dpath .. CCCommonUtilsForLua:getPropByIdGroup("activity_building", resId, "json") .. ".json"
            local atlas = dpath .. CCCommonUtilsForLua:getPropByIdGroup("activity_building", resId, "atlas") .. ".atlas"

            if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
                local animationObj = IFSkeletonAnimation:call("create", json, atlas)
                if animationObj then 
                    animationObj:setAnimation(0, "animation", true)
                    animationObj:setContentSize(200,200)
                    if #positionVec == 3 then 
                        animationObj:setPosition(tonumber(positionVec[1]), tonumber(positionVec[2]))
                        animationObj:setScale(tonumber(positionVec[3]))
                    end
                    self:addChild(animationObj)
                end
            end
        end
        
	end
end

function addSNKPortalUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SNK_Portal then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SNKPortalAddUnders.new(cityInfo,luaMap )
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)
    return ret
end


return SNKPortalAddUnders