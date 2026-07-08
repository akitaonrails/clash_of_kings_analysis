local VoidBattlefieldPortalAddUnders = class("VoidBattlefieldPortalAddUnders", function (  )
    return cc.Layer:create()
end)

function VoidBattlefieldPortalAddUnders:ctor(cityInfo )
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath .. "VoidBattlefield_Portal.json"
    local atlas = dpath .. "sk_VoidBattlefield_Portal.atlas"

    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
			animationObj:setAnimation(0, "dj", true)
			animationObj:setPosition(cc.p(0,-100))
            self:addChild(animationObj)
        end
    end

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local plistPath = rootPath .. "skinparticle/chuansongmen_1.plist"
	local particle = ParticleController:call("createParticleForLua", plistPath)
	local particle1 = ParticleController:call("createParticleForLua", plistPath)
	local particle2 = ParticleController:call("createParticleForLua", plistPath)
	if particle then
		particle:setPosition(cc.p(-18,38))
		particle:setScale(0.6)
		self:addChild(particle)
	end
	if particle1 then
		particle1:setPosition(cc.p(-18,70))
		particle1:setScale(0.8)
		self:addChild(particle1)
	end
	if particle2 then
		particle2:setPosition(cc.p(-19,107))
		particle2:setScale(0.6)
		self:addChild(particle2)
	end
end

function addVoidBattlefieldPortalUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.void_portal then
        return nil
    end
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = VoidBattlefieldPortalAddUnders.new(cityInfo )
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)
    return ret
end


return VoidBattlefieldPortalAddUnders