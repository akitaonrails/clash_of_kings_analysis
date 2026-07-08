local StarrySkyStar = class("StarrySkyStar", cc.Node)

function StarrySkyStar:create(starData)
    local node = StarrySkyStar.new()
    Drequire("game.NightCity.StarrySky.view.StarrySkyStar_ui"):create(node, 0)
    node:initNode(starData)
    return node
end

function StarrySkyStar:initNode(starData)
    self.starData = starData
    local starBaseModel = StarrySkyController.getInstance():getStarBaseModel()
    local config = starBaseModel:getStarBaseConfig(starData.baseId)
    self.maxLevel = config.maxlevel
    self.ui.m_pStarSP:setSpriteFrame(config.icon.."_no_bloom.png")
    local bgImg = string.format("icon_stare_bg%02d.png", config.color)
    self.ui.m_pStarBG:setSpriteFrame(bgImg)

    local function onNodeEvent( event )
		if event == "enter" then
			self:registerEvents()
	    elseif event == "exit" then
			self:unregisterEvents()
	    end
	end
    
	self:registerScriptHandler(onNodeEvent)

    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
    local json = _rootPath.."dresource/sk_StarrySkyBloom2.json"
    local atlas = _rootPath.."dresource/sk_StarrySkyBloom2_Spine.atlas"
    local breath = IFSkeletonAnimation:call("create", json, atlas)
    breath:setAnimation(0, "animation", true)
    self:addChild(breath)

    local json = _rootPath.."dresource/star_jump.json"
    if cc.FileUtils:getInstance():isFileExist(json) then
        local atlas = ""
        local starJump = IFSkeletonAnimation:call("create", json, atlas)
        self:addChild(starJump)

        starJump:call("addNodeToBone", "Dian01", self.ui.m_pStarBG, 3, true)
        starJump:call("addNodeToBone", "Dian02", self.ui.m_pStar, 3, true)
        starJump:setAnimation(0, "animation", false)
        starJump:setTimeScale(1.2)
    end
    self:refreshRedDot()
    self:setShowLevelUp(false)

    local callFunc1 = cc.CallFunc:create(function() self.ui.m_pNameLabel:setString(getLang(config.name)) end)
    local fadeIn1 = cc.FadeIn:create(2)
    local fadeOut1 = cc.FadeOut:create(2)
    local callFunc2 = cc.CallFunc:create(function() self.ui.m_pNameLabel:setString(string.format("LV.%d", self.starData.level)) end)
    local fadeIn2 = cc.FadeIn:create(2)
    local fadeOut2 = cc.FadeOut:create(2)
    local sequence = cc.Sequence:create(callFunc1, fadeIn1, fadeOut1, callFunc2, fadeIn2, fadeOut2)
    self.ui.m_pNameLabel:runAction(cc.RepeatForever:create(sequence))

    local fadeIn = cc.FadeIn:create(2)
    local fadeOut = cc.FadeOut:create(2)
    local sequence = cc.Sequence:create(fadeIn, fadeOut)
    self.ui.m_pNameBG:runAction(cc.RepeatForever:create(sequence))
end

function StarrySkyStar:refreshRedDot()
    local delay = cc.DelayTime:create(0.5)
    local callfunc = cc.CallFunc:create(function()
        local starLevelUpModel = StarrySkyController.getInstance():getStarLevelUpModel()
        local starBaseModel = StarrySkyController.getInstance():getStarBaseModel()
        local starConfig = starBaseModel:getStarBaseConfig(self.starData.baseId)
        local config1 = starLevelUpModel:getStarLevelConfig(self.starData.level + 1, starConfig.upgrade_brightness)
        local config2 = starLevelUpModel:getStarLevelConfig(self.starData.level + 1, starConfig.upgrade_speed)
        local config3 = starLevelUpModel:getStarLevelConfig(self.starData.level + 1, starConfig.upgrade_distance)
        if config1 and config2 and config3 then
            local canUpdate = (self.starData.proArr[1].exp >= config1.charge) 
                                and (self.starData.proArr[2].exp >= config2.charge) 
                                and (self.starData.proArr[3].exp >= config3.charge)
            self.ui.m_pRedDot:setVisible(canUpdate)
        else
            self.ui.m_pRedDot:setVisible(false)
        end
    end)
    local sequence = cc.Sequence:create(delay, callfunc)
    self:runAction(sequence)
end

function StarrySkyStar:registerEvents()
    gNotifierCenter:listen("starry_sky_star_base_updated", self.refreshStarData, self)
end

function StarrySkyStar:unregisterEvents()
    gNotifierCenter:ignore("starry_sky_star_base_updated", self.refreshStarData, self)
end

function StarrySkyStar:getClickNode()
    return self.ui.m_pStarSP
end

function StarrySkyStar:getStarData()
    return self.starData
end

function StarrySkyStar:getBaseId()
    return self.starData.baseId
end

function StarrySkyStar:refreshStarData(starData)
    local data = starData.data
    if self.starData and self.starData.baseId == data.baseId then
        self.starData = data
        self:refreshRedDot()
    end
end

function StarrySkyStar:setShowLevelUp(b)
    self.ui.m_levelUpFlag:setVisible(b)
end

function StarrySkyStar:playLevelUpSpine()
    if not self.m_instantSpine then
        self.m_instantSpine = utils.createSpineAnimation("sk_StarrySkyInstant.atlas", "sk_StarrySkyInstant.json")
        if self.m_instantSpine then 
            self.m_instantSpine:setAnimation(0, "animation", false)
            self:addChild(self.m_instantSpine)
        end 
    end
end


return StarrySkyStar