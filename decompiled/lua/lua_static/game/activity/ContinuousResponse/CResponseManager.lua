
CResponseManager = class("CResponseManager")


local DYNAMIC_PATH = cc.FileUtils:getInstance():getWritablePath().."dresource/"
 

PATH_TYPE = {
	  LOCAL = 0,
	  DYNAMIC = 1,
	  DYNAMIC_SKINPARTICLE = 2,
}

EFFECT_TYPE = {
	TEST = "TEST",
    ENTRY_1 = "ENTRY_1", --词条1
	ENTRY_2 = "ENTRY_2", --词条2
    LEVEL = "LEVEL", -- 等级
}
EffectMap = {
    [EFFECT_TYPE.ENTRY_1] = {josn = "upLevelEffect1.json",atlas = "sk_upLevelEffect1.atlas",action = "ani1_duan"},
	[EFFECT_TYPE.ENTRY_2] = {josn = "upLevelEffect1.json",atlas = "sk_upLevelEffect1.atlas",action = "ani2_duan"},
	[EFFECT_TYPE.LEVEL] = {josn = "upLevelEffect2.json",atlas = "sk_upLevelEffect2.atlas",action = "animation"},
	[EFFECT_TYPE.TEST] = {josn = "scoreEffect1.json",atlas = "sk_scoreEffect1.atlas",action = "animation"},
}


AVATAR_TYPE = {
	NumberEffect = "NumberEffect",
}


AvatarMap = {
    [AVATAR_TYPE.NumberEffect] = {pathType = "king_biography_card_upgrade_number",name = "king_biography_card_upgrade_number"},
}

local cdTime = 3 * 60 

local _CResponseInstance = _CResponseInstance or nil
function CResponseManager:getInstance()
    if not _CResponseInstance then
        _CResponseInstance = CResponseManager.new()
    end
    return _CResponseInstance
end

function CResponseManager:ctor()
	self.m_moduleTypeCDMap = {}
end

function CResponseManager:purge()
	_CResponseInstance = nil
end

function CResponseManager:startCalCD(moduleType)
	local now = GlobalData:call("getWorldTime")
	self.m_moduleTypeCDMap[moduleType] = now
end

function CResponseManager:checkCDTimeEnd(moduleType)
	local now = GlobalData:call("getWorldTime")
	if self.m_moduleTypeCDMap[moduleType] then
		return now > self.m_moduleTypeCDMap[moduleType] + cdTime 
	end
	return true
end


--这里后续要添加 类型 指向不同的位置 目前先预留
function CResponseManager:getFilePath(pathType)
	return DYNAMIC_PATH
end 

function CResponseManager:getSpineNameWithPath(name)

	return self:getFilePath(pathType)..name
end 


function CResponseManager:checkfile(name)

	return cc.FileUtils:getInstance():isFileExist(name)== true
end 
function CResponseManager:getSpine(josn,atlas)

	local  pJosn  = self:getSpineNameWithPath(josn)
	local  pAtlas  = self:getSpineNameWithPath(atlas)
     
	if  self:checkfile(pJosn) and self:checkfile(pAtlas) then 
	     
		return  IFSkeletonAnimation:call("create", pJosn, pAtlas)	 
	end 

	return nil 
end 
--目前只支持播放一次 
function CResponseManager:playEffectOnce(effectType,rootNode,pos)

	
    local effectData = EffectMap[effectType]
    if not effectData then
        return
    end
     
	local  tagSpine = rootNode:getChildByName(effectType)
	if tagSpine then 
        tagSpine:stopAllActions()
	    tagSpine:setAnimation(0,effectData.action,false)
		return 
	end
	local spine =  self:getSpine(effectData.josn,effectData.atlas)
    
	if spine then 

		if pos  then 
			spine:setPosition(pos)
		end 
		

		spine:setToSetupPose()
		spine:setAnimation(0,effectData.action,false)

		rootNode:addChild(spine)
        spine:setName(effectType)
		
	end
    
end

function CResponseManager:getCenterPos(node,pos)

	local nodePosX = node:getContentSize().width
	local nodePosY = node:getContentSize().height

	if pos then 
		nodePosX = nodePosX + pos.x
		nodePosY = nodePosY + pos.y
	end 

	return ccp(nodePosX/2,nodePosY/2)
end 

function CResponseManager:playAvatarAni(type,node,loop,isRemove,pos,cbfun)
    
	local avatarData = AvatarMap[type]
    if not avatarData then
        return
    end
	
    if isRemove then
		local  tagSpine = rootNode:getChildByName(type)
		if tagSpine then 
			node:stopAllActions()
			tagSpine:removeFromParent()
		end
    end

    local aniObj = AvatarController:getInstance():createNodeByAvatarConfig(avatarData.name, 0, 0, loop)
    if aniObj and aniObj.animationObj then
        node:addChild(aniObj)

		if pos  then 
			aniObj:setPosition(pos)
		end 

        local function CallBack(event)
            node:removeChild(aniObj)
            if cbfun then cbfun() end
        end
        aniObj.animationObj:registerSpineEventHandler(CallBack,spEventType.SP_ANIMATION_COMPLETE)
    end
end

return CResponseManager