local AvatarGround = class("AvatarGround", function() return cc.Layer:create() end)

function AvatarGround:create( effectArtName )
	local node = AvatarGround.new()
	return node:init(effectArtName)
end

function AvatarGround:init( effectArtName )
    self.m_effectArtName = effectArtName

	local layer = LuaController:comFunc("getImperialTouchLayer", 0)
	if nil == layer then 
		return false
	end
    layer = tolua.cast(layer, "cc.Node")
    layer = layer:getChildByName("m_avatarGroundNode")
	if nil == layer then
        return false
    end
    local civiType = GlobalData:call("getPlayerInfo"):call("getCivilizationType")
    civiType = civiType == 0 and 1 or civiType
    local curCiviType = tostring(civiType)
    if self.m_effectArtName == "Ground_1_face" then 
        CCLoadSprite:call("loadDynamicResourceByName", "Ground_1_face_" .. curCiviType)
    else
        CCLoadSprite:call("loadDynamicResourceByName", self.m_effectArtName)
    end
    local ccbiName = "ccbi/" .. effectArtName .. "_" .. curCiviType .. ".ccbi"
    local proxy = cc.CCBProxy:create()
    local nodeccb = CCBReaderLoad(ccbiName, proxy, self)
    if nodeccb == nil then 
    	return false
    end
    self:addChild(nodeccb)
    self:setAnimation()
    layer:addChild(self)
    return true
end

function AvatarGround:setAnimation()
    if self.m_effectArtName == "Ground_1_face" and self.m_aniNodes ~= nil then
        local count = self.m_aniNodes:getChildrenCount() 
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local json = rootPath .. "halloweenBat.json"
        local atlas = rootPath .. "halloweenAni_face.atlas"
        if count ~= 0 then 
            if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
                for i=1, count do
                    local animationObj = IFSkeletonAnimation:call("create", json, atlas)
                    if animationObj then
                        self.m_aniNodes:getChildByIndex(i-1):removeAllChildren()
                        animationObj:setAnimation(0, "animation", true)
                        self.m_aniNodes:getChildByIndex(i-1):addChild(animationObj)
                    end
                end
            end
        end
    end
end

return AvatarGround