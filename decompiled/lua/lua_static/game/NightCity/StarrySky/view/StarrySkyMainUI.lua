require("game.NightCity.StarrySky.Controller.StarrySkyController")

StarrySkyMainUI = class("StarrySkyMainUI", PopupBaseView)

local levelUpParticleMoveTime = 1

function StarrySkyMainUI:create()
    CCLoadSprite:call("loadDynamicResourceByName", "StarrySky_face")
    CCLoadSprite:call("loadDynamicResourceByName", "StarrySky_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "StarrySky_face3")
    local node = StarrySkyMainUI.new()
    Drequire("game.NightCity.StarrySky.view.StarrySkyMainUI_ui"):create(node, 0)
    node:initNode()
    return node
end

function StarrySkyMainUI:initNode()
    self:createTouchLayer()
    local function onNodeEvent(event)
		if event == "enter" then
            StarrySkyController.getInstance():clearPlayerData()
            StarrySkyController.getInstance():reqPlayerData()
			self:registerEvents()
	    elseif event == "exit" then
			self:unregisterEvents()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

    self.ui.m_pTitleLabel:setString(getLang("672826"))  -- 星空
    self.ui.m_pRemainingTimeLabel:setString("00:00:00")
    self.ui.m_pItemCountLabel:setString("0")
    self.ui.m_pLevelLabel:setString("0")
    self.ui.m_pExperienceLabel:setString("0/0")
    self.ui.m_pAdvanceLabel:setString(getLang("672828"))    -- 星空图鉴
    self.ui.m_pExpProgress = tolua.cast(self.ui.m_pExpProgress, "cc.ProgressTimer")

    self.updateNode = cc.Node:create()
    self:addChild(self.updateNode)

    self.starNodes = {}
    self.firstEnter = true
    self.lastLevelUpParticleMoveTime = 0

    self.starParentNode = self.ui.m_pStarParentNode

    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
    local json = _rootPath.."dresource/sk_StarrySkyScan.json"
    local atlas = _rootPath.."dresource/sk_StarrySkyScan_Spine.atlas"
    local radar = IFSkeletonAnimation:call("create", json, atlas)
    radar:setVisible(false)
    radar:registerSpineEventHandler(function(event) self:spineEventHandler(event,num) end, spEventType.SP_ANIMATION_COMPLETE)
    self.ui.m_pRadarNode:addChild(radar)
    self.radar = radar

    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
    local json = _rootPath.."dresource/sk_StarrySkyProgressSweep.json"
    local atlas = _rootPath.."dresource/sk_StarrySkyAll_Spine.atlas"
    local progressSweep = IFSkeletonAnimation:call("create", json, atlas)
    self.ui.m_pVFXNode:addChild(progressSweep)
    self.progressSweep = progressSweep

    local x, y = self.ui.m_pTitleNode:getPosition()
    local top = y - 250
    local bottom = 160
    if StarrySkyController.getInstance():checkIsInstantLevelUpOpen() then
        bottom = 280
    end
    local margin = 50
    local size = cc.Director:getInstance():getVisibleSize()
    local layer = cc.LayerColor:create(cc.c4b(255,0,0,0))
    layer:ignoreAnchorPointForPosition(false)
    layer:setContentSize(cc.size(size.width - margin * 2, top - bottom))
    layer:setPosition(size.width / 2, (top+bottom)/2)
    self:addChild(layer)
    self.starAreaLayer = layer

    self.updateNode = cc.Node:create()
    self:addChild(self.updateNode)

    self.itemId = "36013767"

    self:hideInstant()
end

function StarrySkyMainUI:checkShowInstant()
    if CCCommonUtilsForLua:isFunOpenByKey("starry_sky_instant") then
        self.m_instantInfo = StarrySkyController.getInstance():getCanInstantLevelUpInfo()
        if not string.isNilOrEmpty(self.m_instantInfo.baseIdStr) then
            self.ui.m_itemNode:setVisible(true)
            self.ui.m_instantBtn:setVisible(true)
            local iconName = CCCommonUtilsForLua:call("getPropById", tostring(self.m_instantInfo.itemInfo.itemId), "icon")
            local spIcon = CCLoadSprite:call("getSF", iconName..".png")
            if spIcon then
                self.ui.m_itemSpr:setSpriteFrame(spIcon)
                CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_itemSpr, 44, true)
            end
            self.ui.m_itemLabel:setString(tostring(self.m_instantInfo.itemInfo.needCount).."/"..CC_ITOA_K(self.m_instantInfo.itemInfo.count))

            for baseId, node in pairs(self.starNodes) do
                local visible = string.find(self.m_instantInfo.baseIdStr, baseId) ~= nil
                node:setShowLevelUp(visible)
            end
        else
            self.ui.m_instantBtn:setVisible(false)
            self.ui.m_itemNode:setVisible(false)
        end
    end
end

function StarrySkyMainUI:hideInstant()
    self.ui.m_showAttNode:setVisible(false)
    self.ui.m_instantBtn:setVisible(false)
    self.ui.m_itemNode:setVisible(false)
end

function StarrySkyMainUI:spineEventHandler(event, num)
    if event.type == "complete" then
        -- self.radar:setVisible(false)
        self.radar:runAction(cc.FadeOut:create(0.6))
        self.radar:setTimeScale(1.4)
        local sequence = cc.Sequence:create(cc.DelayTime:create(3),
                                        cc.CallFunc:create(function()
                                            -- self.radar:setVisible(true)
                                            self.radar:runAction(cc.FadeIn:create(0.3))
                                            self.radar:setAnimation(0, "animation", false)
                                        end))
        self:runAction(sequence)
    end
end

function StarrySkyMainUI:createTouchLayer()
	local layer = cc.Layer:create()
	layer:setContentSize(cc.size(10, 10))
	self:addChild(layer)

	local worldPos = nil
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
            worldPos = ccp(x, y)
			return true
		elseif eventType == "ended" then
			if ccpDistance(worldPos, ccp(x, y)) < 5 then
				for k,v in pairs(self.starNodes) do
					if isTouchInside(v:getClickNode(), x, y) then
                        self:enterLevelUpForStar(v:getStarData())
						return
					end
				end
			end
		end

        return false
    end
    layer:registerScriptTouchHandler(touchHandle)
    layer:setTouchEnabled(true)
    layer:setSwallowsTouches(false)
    self.touchLayer = layer
end

function StarrySkyMainUI:registerEvents()
    gNotifierCenter:listen("starry_sky_player_data_updated", self.updatePlayerData, self)
    gNotifierCenter:listen("starry_sky_star_datas_updated", self.updateStarData, self)
    gNotifierCenter:listen("starry_sky_star_field_updated", self.onStarFieldUpdated, self)
    gNotifierCenter:listen("starry_sky_star_instant", self.onStarLevelUpInstantEnd, self)

    registerScriptObserver(self, self.onPaySuccess, PAYMENT_COMMAND_RETURN)
end

function StarrySkyMainUI:unregisterEvents()
    gNotifierCenter:ignore("starry_sky_player_data_updated", self.updatePlayerData, self)
    gNotifierCenter:ignore("starry_sky_star_datas_updated", self.updateStarData, self)
    gNotifierCenter:ignore("starry_sky_star_field_updated", self.onStarFieldUpdated, self)
    gNotifierCenter:ignore("starry_sky_star_instant", self.onStarLevelUpInstantEnd, self)

    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function StarrySkyMainUI:onStarLevelUpInstantEnd(data)
    local baseIdStr = data.baseIdStr
    local idArr = string.split(baseIdStr, ",")
    local fun = function()
        for _, baseId in ipairs(idArr) do
            self.starNodes[baseId]:playLevelUpSpine()
        end
    end

    local fun2 = function()
        self.lastLevelUpParticleMoveTime = os.time()
        StarrySkyController.getInstance():reqPlayerData()

        for _, baseId in ipairs(idArr) do
            local x, y = self.starNodes[baseId]:getPosition()
            self:showFlyToExpParticle(ccp(x,y))
            
            self.starNodes[baseId]:removeFromParent()
            self.starNodes[baseId] = nil
        end

        self:showInstantAtt(data)
    end

    local seq = cc.Sequence:create(cc.CallFunc:create(fun), cc.DelayTime:create(1), cc.CallFunc:create(fun2))
    self:runAction(seq)
end

function StarrySkyMainUI:showInstantAtt(data)
    if not self.m_instantInfo then return end
    
    self.ui.m_showAttNode:setVisible(true)
    self.ui.m_showAttNode:setOpacity(0)
    local seq = cc.Sequence:create(cc.FadeIn:create(0.3), cc.DelayTime:create(2.5), cc.CallFunc:create(function()
                                            self.ui.m_showAttNode:setVisible(false)
                                        end))
    self.ui.m_showAttNode:runAction(seq)

    self.ui.m_attListNode:removeAllChildren()
    local attList = StarrySkyController.getInstance():getStarDataAttList(data)

    local attCount = 0
    for key, value in pairs(attList) do
        attCount = attCount + 1
    end
    local lineNum = math.floor((attCount + 1) / 2)

    local originDesY = 130
    local originListHeight = 90
    local originBgHeight = 164

    if lineNum > 2 then
        local disHeight = (lineNum - 2) * 30
        self.ui.m_attBg:setPreferredSize(cc.size(self.ui.m_attBg:getContentSize().width, originBgHeight + disHeight))
        self.ui.m_attDesLabel:setPositionY(originDesY + disHeight)
        self.ui.m_attListNode:setContentSize(cc.size(self.ui.m_attListNode:getContentSize().width, originListHeight + disHeight))
    end

    local index = 0 
    for des, valueStr in pairs(attList) do
        local node = cc.Node:create()
        local desLabel = cc.LabelTTF:create(des, "Helvetica", 18)
		desLabel:setColor(cc.c3b(147, 147, 147))
        desLabel:setAnchorPoint(ccp(0, 0.5))
        desLabel:setVerticalAlignment(kCCVerticalTextAlignmentCenter)
        desLabel:setHorizontalAlignment(kCCTextAlignmentLeft)
        local size = desLabel:getContentSize()
        if size.width > 200 then size.width = 200 end
        desLabel:setDimensions(cc.size(200, 0))

        local valueLabel = cc.LabelTTF:create(valueStr, "Helvetica", 18)
		valueLabel:setColor(cc.c3b(18, 195, 38))
        valueLabel:setAnchorPoint(ccp(0, 0.5))
        valueLabel:setVerticalAlignment(kCCVerticalTextAlignmentCenter)
        valueLabel:setHorizontalAlignment(kCCTextAlignmentLeft)
        valueLabel:setPositionX(size.width + 7)

        node:addChild(desLabel)
        node:addChild(valueLabel)
        self.ui.m_attListNode:addChild(node)
        local x = (index % 2) * 280
        local y = self.ui.m_attListNode:getContentSize().height - math.floor(index / 2) * 40
        node:setPosition(x, y)
        index = index + 1
    end
end

function StarrySkyMainUI:onPaySuccess(param)
    local info = ToolController:call("getToolInfoByIdForLua",tonumber(self.itemId))
	local count = info ~= nil and info:call("getCNT") or 0
    if count > 0 then
        local uuid = info:getProperty("uuid")
        utils.requestServer('item.use', {{"uuid",CCString:create(uuid)}, {"num",CCInteger:create(count)}}, nil, function(tbl)
            info:call("setCNT", tonumber(tbl.count))
            StarrySkyController.getInstance():addGazingNum(count)
        end)
    end
end

function StarrySkyMainUI:onClickInstant()
    if not self.m_instantInfo then return end
    if not string.isNilOrEmpty(self.m_instantInfo.baseIdStr) then
        StarrySkyController.getInstance():reqStarLevelUpInstant(self.m_instantInfo.baseIdStr)
        self:hideInstant()
        self.m_isInstant = true
        self:stopSomeAnimation()
    end
end

function StarrySkyMainUI:onReturnButtonClicked()
    self:call("closeSelf")
end

function StarrySkyMainUI:onHelpClicked()
    LuaController:call("showFAQ", StarrySkyController.faqID)
end

function StarrySkyMainUI:onAddItemClicked()
    local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(self.itemId)
    PopupViewController:call("addPopupView", view)
end

function StarrySkyMainUI:onAdvanceClicked()
    self.ui.m_pRedDot:setVisible(false)
    local view = Drequire("game.NightCity.StarrySky.view.StarrySkyDomainUI"):create()
    PopupViewController:addPopupView(view)
end

function StarrySkyMainUI:enterLevelUpForStar(starData)
    local view = Drequire("game.NightCity.StarrySky.view.StarrySkyLevelUpUI"):create(starData, function(baseId, levelUp)
        print("enterLevelUpForStar "..tostring(levelUp))
        if levelUp then
            self.lastLevelUpParticleMoveTime = os.time()
            StarrySkyController.getInstance():reqPlayerData()
            
            local x, y = self.starNodes[baseId]:getPosition()
            self:showFlyToExpParticle(ccp(x,y))
            
            self.starNodes[baseId]:removeFromParent()
            print("removeStar "..baseId)
            self.starNodes[baseId] = nil
            self:hideInstant()
        else
            self:checkShowInstant()
        end
    end)
    PopupViewController:addPopupView(view)
    self:stopSomeAnimation()
end

function StarrySkyMainUI:stopSomeAnimation()
    self.radar:clearTracks()
    self.radar:stopAllActions()
    self.radar:setVisible(false)
    self:stopAllActions()
    self.ui.m_showAttNode:setOpacity(255)
    self.ui.m_showAttNode:setVisible(false)
end

function StarrySkyMainUI:updatePlayerData()
    print("firstEnter=", self.firstEnter)
    local playerData = StarrySkyController.getInstance():getPlayerData()

    local gazingNum = playerData:getGazingNum()
    local gazingLimitNum = playerData:getGazingLimitNum()

    self.ui.m_pItemCountLabel:setString(string.format("%d/%d", gazingLimitNum - gazingNum, gazingLimitNum))    
    self.ui.m_pItemCountLabel:setTextColor(gazingNum == gazingLimitNum and cc.c4b(255,0,0,255) or cc.c4b(255,255,255,255))
    self.ui.m_pRemainingTimeNode:setVisible(gazingNum > 0)

    local playerLevelModel = StarrySkyController.getInstance():getPlayerLevelModel()
    local upperBoundExp, lowerBoundExp = playerLevelModel:getExpBounds(playerData:getExp())
    local delta = upperBoundExp - lowerBoundExp

    local updateExpLabel = function()
        self.ui.m_pExperienceLabel:setString(string.format("%d/%d", playerData:getExp(), upperBoundExp))
        self.ui.m_pExpProgress:setPercentage(playerData:getExp() * 100 / upperBoundExp)
        local lastLevel = tonumber(self.ui.m_pLevelLabel:getString())
        if self.firstEnter then
            local alreadyEnter = cc.UserDefault:getInstance():getBoolForKey("already_enter_starrysky", false)
            self.ui.m_pRedDot:setVisible(not alreadyEnter)
            cc.UserDefault:getInstance():setBoolForKey("already_enter_starrysky", true)
        elseif lastLevel ~= playerData:getLevel() then
            self.ui.m_pRedDot:setVisible(true)
            self.progressSweep:setAnimation(0, "animation", false)
        else
            self.progressSweep:setAnimation(0, "animation", false)
        end
        self.ui.m_pLevelLabel:setString(tostring(playerData:getLevel()))
    end

    local deltaTime = levelUpParticleMoveTime - os.time() + self.lastLevelUpParticleMoveTime
    print("StarrySkyMainUI:updatePlayerData deltaTime="..deltaTime)
    local delay = cc.DelayTime:create(deltaTime)
    local callfunc = cc.CallFunc:create(updateExpLabel)
    local sequence = cc.Sequence:create(delay, callfunc)
    self:runAction(sequence)

    local recoverTS = playerData:getNextRecoverTime()
    local currTime = getTimeStamp() * 1000
    if currTime > recoverTS then
        self:unscheduleUpdateForTimeout()
    else
        self.recoverTS = recoverTS / 1000
        scheduleUpdate(self.updateNode, function(what, dt)
            self:update(dt)
        end)
    end
end

function StarrySkyMainUI:onStarFieldUpdated(data)
    local starFieldEffectModel = StarrySkyController.getInstance():getStarFieldEffectModel()
    local starFieldModel = StarrySkyController.getInstance():getStarFieldModel()
    local starFieldConfig = starFieldModel:getStarFieldById(data.fieldId)
    local effectConfig = starFieldEffectModel:getStarEffectForLevel(starFieldConfig.effect_group, data.fieldLevel)
    dump({effectConfig=effectConfig, data=data})
    if effectConfig.effect_value then
        local desc = getLang(DataController.LuaEffectController:getEffectDescStr(effectConfig.effect))
        local effectFormatStr = DataController.LuaEffectController:getEffectFormatStr(effectConfig.effect, effectConfig.effect_value)
        LuaController:flyHint("", "", string.format("%s%s %s", getLang("672850"), desc, effectFormatStr))
    end
end

function StarrySkyMainUI:unscheduleUpdateForTimeout()
    unscheduleUpdate(self.updateNode)
    self.recoverTS = nil
    local playerData = StarrySkyController.getInstance():getPlayerData()
    local gazingNum = playerData:getGazingNum()
    if gazingNum > 0 then
        local sequence = cc.Sequence:create(cc.DelayTime:create(2),
                                        cc.CallFunc:create(function()
                                            StarrySkyController.getInstance():reqPlayerData()
                                        end))
        self:runAction(sequence)
    end
end

function StarrySkyMainUI:updateStarData(starChangeData)
    local deltaTime =  levelUpParticleMoveTime - os.time() + self.lastLevelUpParticleMoveTime
    print("StarrySkyMainUI:updateStarData deltaTime="..deltaTime)
    if deltaTime < 0 then
        self:realUpdateStarData(starChangeData)
    else
        local delay = cc.DelayTime:create(deltaTime)
        local callfunc = cc.CallFunc:create(function()
            self:realUpdateStarData(starChangeData)
        end)
        local sequence = cc.Sequence:create(delay, callfunc)
        self:runAction(sequence)
    end
end

function StarrySkyMainUI:realUpdateStarData(starChangeData)
    local newlyAddedStars = starChangeData.newlyAdded
    local allOwnedStars = starChangeData.allOwnedStars

    local starClass = Drequire("game.NightCity.StarrySky.view.StarrySkyStar")
    local sz = self.starAreaLayer:getContentSize()
    local posAdjust = ccp(40,160)
    if StarrySkyController.getInstance():checkIsInstantLevelUpOpen() then
        posAdjust = ccp(40, 280)
    end
    local playerData = StarrySkyController.getInstance():getPlayerData()
    local starData = playerData:getStarData()

    local radarTime = self.firstEnter and 2.86 or 2
    if self.firstEnter then
        radarTime = 2.86
        self.radar:setTimeScale(1.4)
    else
        radarTime = 2
        self.radar:setTimeScale(2)
    end
    
    for k,v in pairs(self.starNodes) do
        if not allOwnedStars[k] then
            print("removeStar "..k)
            self.starNodes[k]:removeFromParent()
            self.starNodes[k] = nil
        end
    end

    local ws = self.ui.m_pRadarNode:convertToWorldSpace(ccp(0,0))
    local ns = self.starParentNode:convertToNodeSpace(ws)
    local angles = {}
    local positions = {}
    for k,v in pairs(starData) do
        if not self.starNodes[v.baseId] then
            local pos = mapRangeForPoint(v.position, ccp(0,0), ccp(350,580), ccp(0, 0), ccp(sz.width, sz.height))
            pos = cc.pAdd(pos, posAdjust)

            local delta = cc.pSub(pos, ns)
            local angle = (math.atan2(delta.y, delta.x) - math.pi / 2.0) % (math.pi * 2.0)
            angle = angle / (math.pi * 2.0)
            table.insert(angles, angle)
            table.insert(positions, pos)
        else
            table.insert(angles, false)
            table.insert(positions, ccp(0, 0))
        end
    end

    self.touchLayer:setTouchEnabled(false)
    self.radar:setVisible(true)
    self.radar:setOpacity(255)
    self.radar:setAnimation(0, "animation", false)

    --self:hideInstant()

    scheduleForTime(self.updateNode, function(time)
        local normalized = time / radarTime
        for k,v in pairs(angles) do
            if v and normalized >= v then
                if self.firstEnter then
                    local star = starClass:create(starData[k])
                    star:setPosition(positions[k])
                    self.starParentNode:addChild(star)
                    self.starNodes[starData[k].baseId] = star
                else
                    -- self:showStarFlyInParticle(positions[k])
                    -- local delay = cc.DelayTime:create(levelUpParticleMoveTime)
                    -- local callfunc = cc.CallFunc:create(function()
                    --     local star = starClass:create(starData[k])
                    --     star:setPosition(positions[k])
                    --     self.starParentNode:addChild(star)
                    --     self.starNodes[starData[k].baseId] = star
                    -- end)
                    -- self:runAction(cc.Sequence:create(delay, callfunc))
                    -- 2025.7.17策划需求变动,不需要星星飞入动画因此取消runAction
                    local star = starClass:create(starData[k])
                    star:setPosition(positions[k])
                    self.starParentNode:addChild(star)
                    self.starNodes[starData[k].baseId] = star
                end
                angles[k] = false
            end
        end
    end, function()
        self.touchLayer:setTouchEnabled(true)
        -- self.radar:setVisible(false)
        self.radar:runAction(cc.FadeOut:create(0.6))
        self.firstEnter = false
        self:hideInstant()
        self:checkShowInstant()
    end, radarTime)
end

function StarrySkyMainUI:showFlyToExpParticle(startPos)
    local ws = self.ui.m_pLevelLabel:convertToWorldSpace(ccp(0,0))
    local ns = self.starParentNode:convertToNodeSpace(ws)
    self:showParticle(startPos, ns)
end

function StarrySkyMainUI:showStarFlyInParticle(endPos)
    local ws = self.ui.m_pItemCountLabel:convertToWorldSpace(ccp(0,0))
    local ns = self.starParentNode:convertToNodeSpace(ws)
    self:showParticle(ns, endPos)
end

function StarrySkyMainUI:showParticle(startPos, endPos)
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
    local particlePath = _rootPath.."dresource/skinparticle/maoxiandao_lizi_04.plist"
    if cc.FileUtils:getInstance():isFileExist(particlePath) then
        local particle = ParticleController:call("createParticleForLua", particlePath)
        particle:setPosition(startPos)
        self.starParentNode:addChild(particle)
        local move = cc.MoveTo:create(levelUpParticleMoveTime, endPos)
        local remove = cc.RemoveSelf:create()
        particle:runAction(cc.Sequence:create(move, remove))
    end
end

function StarrySkyMainUI:update(dt)
    local currTime = getTimeStamp()
    if currTime > self.recoverTS then
        self:unscheduleUpdateForTimeout()
        return
    end

    local deltaTime = math.floor(self.recoverTS - currTime)
    local hour = math.floor(deltaTime / 3600)
    deltaTime = deltaTime - hour * 3600
    local minute = math.floor(deltaTime / 60)
    deltaTime = deltaTime - minute * 60
    
    local timeStr = string.format("%02d:%02d:%02d", hour, minute, deltaTime)
    self.ui.m_pRemainingTimeLabel:setString(timeStr)
end

return StarrySkyMainUI