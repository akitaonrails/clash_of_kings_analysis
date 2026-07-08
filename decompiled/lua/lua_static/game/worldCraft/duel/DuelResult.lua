local DuelResult = class("DuelResult", cc.Layer)

ccb["DuelResultAni"] = ccb["DuelResultAni"] or {}

local particleArr = {
    {
        parentName = "m_fireRoot",
        particles = {
            "WorldCraft_fire1",
            "WorldCraft_fire2",
            "WorldCraft_fire3"
        }
    },
    {
        parentName = "m_huoxingRoot",
        particles = {
            "WorldCraft_huoxing"
        }
    },
}

function DuelResult:create(data)
    local layer = DuelResult.new(data)
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
    Drequire("game.worldCraft.duel.DuelResult_ui"):create(layer, 0)
    if layer:initLayer() then return layer end
end

function DuelResult:ctor(data)
    self.winTime = atoi(data.winTime)
    self.pointId = data.pointId
    self.player = data.player
    self.showFight = false
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    table.sort(self.player, self.ctrl.sortByCamp)
end

function DuelResult:initLayer()
    self.aniManager = ccb["DuelResultAni"]["mAnimationManager"]
    
    local winner

    self.showFight = table.getn(self.player) > 0

    for _, user in ipairs(self.player) do
        local index = atoi(user.camp)

        self.ui["m_sText" .. index]:setString("#" .. user.kingdom)
        self.ui["m_text" .. index]:setString(user.name)

        local info_pic      = user.pic
        local info_picVer   = atoi(user.picVer)
        local info_uid      = user.uid
        local info_picfraId = user.picfraId or "" 

        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 80)				
        self.ui["m_iconNode" .. index]:removeAllChildren()
        self.ui["m_iconNode" .. index]:addChild(headIcon)

        if user.win == "1" then winner = user end

        local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(user.banner)
        local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
        local sf = CCLoadSprite:call("loadResource", banner)
        if sf then
            self.ui["m_bannerIcon" .. index]:setSpriteFrame(sf)
        end
    end

    if winner then
        self.ui.m_wText1:setString("#" .. winner.kingdom)
        self.ui.m_wText2:setString(winner.name)

        local info_pic      = winner.pic
        local info_picVer   = atoi(winner.picVer)
        local info_uid      = winner.uid
        local info_picfraId = winner.picfraId or "" 

        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 80)				
        self.ui.m_wIconNode:removeAllChildren()
        self.ui.m_wIconNode:addChild(headIcon)

        local bgPath = self.ctrl:getCampBg(winner.camp)
        local bgSf = CCLoadSprite:call("loadResource", bgPath)
        self.ui.m_wBg:setSpriteFrame(bgSf)

        local flagPath = self.ctrl:getCampFlag(winner.camp)
        local flagSf = CCLoadSprite:call("loadResource", bgPath)
        self.ui.m_wFlag:setSpriteFrame(flagSf)

        local body = winner.pic .. "_bust.png"
        local icon = CCLoadSprite:createSprite(body, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON_BUST)
        self.ui.m_wBody:removeAllChildren()
        self.ui.m_wBody:addChild(icon)

        local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(winner.banner)
        local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
        local sf = CCLoadSprite:call("loadResource", banner)
        if sf then
            self.ui.m_wBanner:setSpriteFrame(sf)
        end

        local addEffect = self.ctrl:getAddDuelEffect(self.pointId, self.winTime)
        self.ui.m_wBuff:setString(addEffect)
    end

    return true
end

function DuelResult:addParticles()
    for _, value in ipairs(particleArr) do
        local parent = self.ui[value.parentName]
        if parent then
            parent:removeAllChildren()
            for index, particle in ipairs(value.particles) do
                local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
                local plistPath = string.format("%s%s%s", rootPath, particle, ".plist")
                local particle = ParticleController:call("createParticleForLua", plistPath)
                if particle then
                    parent:addChild(particle)
                end
            end
        end
    end
end

function DuelResult:onEnter()
    self:enter()
end

function DuelResult:onExit()

end

function DuelResult:enter()
    local wpath = cc.FileUtils:getInstance():getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath .. "WorldCraft_Fight_face.json"
    local atlas = dpath .. "sk_WorldCraft_Fight_face.atlas"

    if cc.FileUtils:getInstance():isFileExist(json) == false
        or cc.FileUtils:getInstance():isFileExist(atlas) == false then
        json = "Spine/World/rm.json"
        atlas = "World/World_3.atlas"
    end

    self.vsSpine = IFSkeletonAnimation:call("create", json, atlas)
    if self.vsSpine then 
        self.vsSpine:setToSetupPose()
        self.vsSpine:setAnimation(0, "animation", false)

        local function CallBack(event)
            if event.animation == "animation" and event.eventData and event.eventData.name == "play_plist" then
                self:addParticles()
            end
        end
        self.vsSpine:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_EVENT)
        self.vsSpine:setScale(1)
        self.ui.m_vsSpineNode:addChild(self.vsSpine)
    end

    local function callback() self:fight() end
    self.aniManager:setAnimationCompletedCallback(callback)    
    self.aniManager:runAnimationsForSequenceNamed("enter")
end

function DuelResult:fight()
    if self.showFight then
        self:addSpine()  
        local function callback() self:exit() end
        self.aniManager:setAnimationCompletedCallback(callback) 
        self.aniManager:runAnimationsForSequenceNamed("fight")
    else
        self:removeSelf()
    end
end

function DuelResult:exit()
    local function callback() self:removeSelf() end 
    self.aniManager:setAnimationCompletedCallback(callback)
    self.aniManager:runAnimationsForSequenceNamed("exit")
end

function DuelResult:removeSelf()
    self:removeFromParent()
end

function DuelResult:addSpine()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    
    local p1Name = string.join("", rootPath, "skinparticle/", "victory_lizi1.plist")
    local p2Name = string.join("", rootPath, "skinparticle/", "victory_lizi2.plist")
    
    local battle_result_par_1 = ParticleController:call("createParticleForLua", p1Name)
	local battle_result_par_2 = ParticleController:call("createParticleForLua", p2Name)
    
    battle_result_par_1:setPosition(0, 0)
	battle_result_par_1:setScale(0.7)
	battle_result_par_2:setPosition(0, 0)
    battle_result_par_2:setScale(1)
    
    self.ui.m_spineNode:addChild(battle_result_par_1)
    self.ui.m_spineNode:addChild(battle_result_par_2)
    
    local json = "lianmengjiesuan.json"
	local atlas = "sk_lianmengjiesuan.atlas"
	local jsonFile = string.join("", rootPath, json)
	local atlasFile = string.join("", rootPath, atlas)
	if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
		local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
		if animationObj then
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, "victory" , false)
			animationObj:setPosition(0, 0)
			self.ui.m_spineNode:addChild(animationObj)
		end
	end
end

return DuelResult