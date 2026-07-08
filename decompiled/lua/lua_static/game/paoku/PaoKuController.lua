local Utils = Drequire('game.formationTrain.utils.Utils')

local PaoKuController = class("PaoKuController")

local PaoKuCtrlInstance = nil
function PaoKuController.getInstance()
	if PaoKuCtrlInstance == nil then
		PaoKuCtrlInstance = PaoKuController.new()
	end
	return PaoKuCtrlInstance
end

function PaoKuController:ctor()   
    self.m_guideId = ""
    self.m_mainData = {}
end

function PaoKuController:purge() 
    PaoKuCtrlInstance = nil
end

function PaoKuController:reqData(activityId, callback)
    self.m_activityId = activityId
    self.m_reqCallback = callback
    require("game.paoku.PaoKuCommands"):reqData(activityId)
end

function PaoKuController:reqReward(activityId, levelId)
    require("game.paoku.PaoKuCommands"):reqReward(activityId, levelId)
end

function PaoKuController:handleReqData(data)
    if self.m_activityId == "ParkourGame_1" then
        self:handleRandomGame(data)
    elseif self.m_activityId == "ParkourGame_3" then
        self:handleMainGame(data)
    end
 
    if self.m_reqCallback then
        self.m_reqCallback(data, self.m_activityId)
    end
end

function PaoKuController:handleRandomGame(data)
    -- 随机关卡 curLevel cdTime winTime time rewardId
    self.m_randomGameData = data
end

function PaoKuController:handleMainGame(data)
    -- 主线关卡
    local bReward = tonumber(data.curReward)
    local bHaveNext = not string.isNilOrEmpty(data.nextId)
    if bReward > 0 and bHaveNext then -- 当前关领过奖并且有下一关 就把下一关设置成当前关 对前端来说 当前关就是没打的关 最后一关除外
        self.m_mainData.curId = data.nextId
        self.m_mainData.curLevel = self:getMainLevelById(data.nextId)
    else
        self.m_mainData.curId = data.curId
        self.m_mainData.curLevel = self:getMainLevelById(data.curId)
    end
    self.m_mainData.bReward = false
    if not bHaveNext and bReward then
        self.m_mainData.bReward = true
    end

    self.m_mainData.serverReward = 1 -- 1新服 0老服
    if data.serverReward then
        self.m_mainData.serverReward = tonumber(data.serverReward)
    end
end

function PaoKuController:getRandomGameData()
    return self.m_randomGameData
end 

function PaoKuController:getMainData()
    return self.m_mainData
end

function PaoKuController:handleReqReward(data)
    createTableFlyReward(data.rewardArray)
    createTableFlyReward(data.sRewardArray)
    if data.data then
        self:handleMainGame(data.data)
    else
        self:handleRandomGame(data)
    end
    CCSafeNotificationCenter:postNotification("PaoKuResulteView_onReward")
end

function PaoKuController:playGame(activityId)
    local func = function(data, activityId)
        if activityId == "ParkourGame_1" then -- 酒馆随机关卡
            local view = Drequire('game.paoku.View.PaoKuRandomLevelView'):create(data)
            PopupViewController:addPopupView(view)
        elseif activityId == "ParkourGame_3" then -- 主线关卡
            local view = Drequire('game.paoku.mainLevel.PaoKuMainLevelView'):create()
            PopupViewController:addPopupInView(view)
        end
    end

    if activityId == "ParkourGame_3" and self.m_mainData and self.m_mainData.curId then
        func(nil, activityId)
        return
    end

    self:reqData(activityId, func)
end

function PaoKuController:playGameWithGuideId(levelId, guideId)
    self.m_guideId = guideId
    local fileName = self:getLevelById(levelId)
    self:playGameWithFileName(fileName)
end

function PaoKuController:playGameWithFileName(fileName)
    self.m_fileName = fileName
    local function cb()
        local view = Drequire('game.paoku.View.PaoKuGameView'):createWithFileName(self.m_fileName)
        PopupViewController:addPopupInView(view)
    end
    self:showSpineCloud(cb)
end

function PaoKuController:endGame()
    if not string.isNilOrEmpty(self.m_guideId) then
        LuaScriptGuideController:getInstance():push(self.m_guideId)
        self.m_guideId = ""
    end
end

function PaoKuController:getConfig()
    return luaXmlController:getGroupByKey("luaxml_parkour_level_base")
end

function PaoKuController:getLevelById(id)
    local config = self:getConfig()
    if config and config[id] then
        return config[id].json
    end
    return nil
end

function PaoKuController:getGuideId()
    return self.m_guideId
end

function PaoKuController:getGameActivityId()
    return self.m_gameActivityId
end

function PaoKuController:setGameActivityId(actId)
    self.m_gameActivityId = actId
end

function PaoKuController:getCurLevelIdByActivityId(actId)
    if actId == "ParkourGame_1" then
        return self.m_randomGameData.curLevel
    end
    if actId == "ParkourGame_3" then
        return self.m_mainData.curLevel
    end
end

function PaoKuController:processChangeDay()
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if isFunOpenByKey("parkour_game_main") and mainCityLv >= 3 then
        self:reqData("ParkourGame_3")
    end
end

function PaoKuController:getRewardListByActivityId(actId)
    local list = {}
    if actId == "ParkourGame_1" then
        table.insert(list, self.m_randomGameData.rewardId)
    elseif actId == "ParkourGame_3" then
        local config = self:getMainLevelConfigById(self.m_mainData.curId)
        local rewardId = config.reward
        local sRewardId = config.s_reward
        if self.m_mainData.serverReward == 0 then
            rewardId = config.reward_1
            sRewardId = config.s_reward_1
        end

        table.insert(list, rewardId)
        if sRewardId then
            table.insert(list, sRewardId)
        end
    end
    return list
end

function PaoKuController:showCloud(cb)
    ccb["cloud"] = ccb["cloud"] or {}

    local function addCloudAndFadeIn()
		local winsize = cc.Director:getInstance():getIFWinSize()
        local guiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX - 2)
        local node = guiLayer:getChildByName("cloud")
        if node then
            local aniNode = CCBReaderLoad("CloudLua", cc.CCBProxy:create(), self)
            aniNode:setPosition(winsize.width * 0.5, winsize.height * 0.5)
            node:addChild(aniNode)
            aniNode:setName("cloudAni")
            local animationManager = ccb["cloud"]["mAnimationManager"]
            animationManager:runAnimationsForSequenceNamed("FadeIn")
        end
	end

    local function removeCloud()
        local guiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX - 2)
        local node = guiLayer:getChildByName("cloud")
        if node then
            local ani = node:getChildByName("cloudAni")
            if ani then
                ani:removeFromParent()
            end 
        end
	end

    local node = cc.Node:create()
    local guiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX - 2)
    guiLayer:addChild(node)
    node:setName("cloud")

    local seq = cc.Sequence:create(cc.CallFunc:create(addCloudAndFadeIn), cc.DelayTime:create(1), cc.CallFunc:create(removeCloud), cc.CallFunc:create(cb), cc.RemoveSelf:create())
	node:runAction(seq)
end

function PaoKuController:getMainLevelConfigByType(type)
    if not self.m_mainLevelConfigMap then
        local xmlData = luaXmlController:getGroupByKey("luaxml_parkour_level_main")
        self.m_mainLevelConfigMap = luaXmlController:getCloneLuaXml(xmlData)
    end
    if not self.m_mainLevelConfig then
        self.m_mainLevelConfig = {}
    end
    if not self.m_mainLevelConfig[type] then
        self.m_mainLevelConfig[type] = {}
        for _, value in pairs(self.m_mainLevelConfigMap) do
            if type == value.type then
                table.insert(self.m_mainLevelConfig[type], value)
            end
        end
        table.sort(self.m_mainLevelConfig[type], function(a, b) return tonumber(a.level) < tonumber(b.level) end)
    end

    return self.m_mainLevelConfig[type]
end

function PaoKuController:getMainLevelConfigById(id)
    if not self.m_mainLevelConfigMap then
        local xmlData = luaXmlController:getGroupByKey("luaxml_parkour_level_main")
        self.m_mainLevelConfigMap = luaXmlController:getCloneLuaXml(xmlData)
    end
    return self.m_mainLevelConfigMap[id]
end


function PaoKuController:getMainLevelById(levelId)
    if not self.m_mainLevelConfigMap then
        local xmlData = luaXmlController:getGroupByKey("luaxml_parkour_level_main")
        self.m_mainLevelConfigMap = luaXmlController:getCloneLuaXml(xmlData)
    end
    local config = self.m_mainLevelConfigMap[levelId]
    return tonumber(config.level)
end

function PaoKuController:checkMainCurLevelCanAttack()
    if not self.m_mainData then
        return false
    end

    local curId = self.m_mainData.curId
    local bReward = self.m_mainData.bReward
    if not string.isNilOrEmpty(curId) and bReward == false then

    else
        return false
    end
    
    local condition = luaXmlController:getPropByIdGroup("luaxml_parkour_level_main", curId, "condition")
    if not string.isNilOrEmpty(condition) then
        local vec = string.split(condition, ";")
        if #vec == 2 then
            local buildType = tonumber(vec[1])
            local needLevel = tonumber(vec[2])
            local buildId = FunBuildController:call("getMaxLvBuildByType", buildType)
            local info = FunBuildController:call("getFunbuildForLua", tonumber(buildId))
            local buildLevel = info:getProperty("level")
            if buildLevel == 30 then
                buildLevel = buildLevel + info:getProperty("starNum")
            end
            if needLevel > buildLevel then
                return false
            end
        end
    end
    return true
end


function PaoKuController:loadGameResource()
    local resArr = {
        "PaoKuGame_face",
        "Shitouren",
        "Shitouren2",
        "Banrenma",
        "Banrenma2",
        "Yeren",
        "Bullet",
        "PaoKuMoster_1",
        "BlueSoldier"
    }

    local resConfig = CCCommonUtilsForLua:getPropByIdGroup("parkour_game", "parkour_game", "k1")
    local arr = string.split(resConfig, ";")
    for _, res in ipairs(arr) do
        if not string.isNilOrEmpty(res) then
            table.insert(resArr, res)
        end
    end
    
    for _, res in ipairs(resArr) do
        self:loadPaoKuResByName(res)
    end

    -- 预热：把游戏期间会用到的精灵帧名全部 loadResource 一遍。
    -- plist 已经在上面 addSpriteFrames 加载完，这里的 loadResource 主要走"动态小图"
    -- 通道，对个别没在 plist 里的散图也会即时加载 + 上 GPU，避免首次 createSprite
    -- 时才触发 IO/上传引起卡顿（PaoKuEnemySystem:addCache 第 1 批最容易暴露这个问题）。
    -- self:_preheatGameSprites()
end

-- 把 EnemyConfig / BulletConfig / BlockConfig / BarrelConfig / SoldierConfig 等
-- 配置里所有 sprite 帧名集中跑一次 CCLoadSprite:loadResource，去重之后单次预热。
-- 任意 config 字段缺失 / nil 直接跳过，整段不抛错。
function PaoKuController:_preheatGameSprites()
    local PaoKuCommon = require("game.paoku.PaoKuCommon")
    local seen = {}
    local function add(name)
        if name == nil then return end
        if type(name) ~= "string" or name == "" then return end
        if seen[name] then return end
        seen[name] = true
        -- 走 CCLoadSprite 的"动态小图"通道；命中 plist 缓存的就是 O(1) hash 查找，
        -- 未命中的会真正去解贴图 + 上传，这部分正是要被吸到 loading 阶段的开销。
        pcall(function() CCLoadSprite:call("loadResource", name) end)
    end

    local function addListField(list, field)
        if type(list) ~= "table" then return end
        for _, cfg in ipairs(list) do
            add(cfg[field])
        end
    end

    addListField(PaoKuCommon.EnemyConfig, "spriteName")
    addListField(PaoKuCommon.EnemyConfig, "shadowName")
    addListField(PaoKuCommon.BulletConfig, "spriteName")
    addListField(PaoKuCommon.BlockConfig,  "spriteName")
    addListField(PaoKuCommon.BlockConfig,  "changeSpriteName")
    addListField(PaoKuCommon.BarrelConfig, "spriteName")
    addListField(PaoKuCommon.BarrelConfig, "explodeName")
    addListField(PaoKuCommon.SoldierConfig, "spriteName")
    addListField(PaoKuCommon.SoldierConfig, "shadowName")
end

function PaoKuController:loadPaoKuResByName(res)
    local function loadLocalRes(res)
        local path = "Paoku/"..res..".plist"
        cc.SpriteFrameCache:getInstance():addSpriteFrames(path)
    end
    
    if DynamicResourceController2:call("checkDynamicResource", "Paoku_face") then
        local bLoad = CCLoadSprite:call("loadDynamicResourceByName", res)
        if not bLoad then
            loadLocalRes(res)
        end
    else
        loadLocalRes(res)
    end
end

function PaoKuController:checkMainNextLevelChangeType()
    if not self.m_mainData then
        return false
    end

    local curId = self.m_mainData.curId
    if string.isNilOrEmpty(curId) then
        return false
    end

    -- 1) 找到 mainData.curId 对应的主线关卡配置
    local curConfig = self:getMainLevelConfigById(curId)
    if not curConfig then
        return false
    end

    local curType = curConfig.type
    local nextId = curConfig.nextId
    if string.isNilOrEmpty(curType) or string.isNilOrEmpty(nextId) then
        return false
    end

    -- 2) 根据 nextId 找到下一关配置，比较 area 是否相同
    local nextConfig = self:getMainLevelConfigById(nextId)
    if not nextConfig then
        return false
    end

    local nextType = nextConfig.type
    if string.isNilOrEmpty(nextType) then
        return false
    end

    return tostring(curType) ~= tostring(nextType)
end


function PaoKuController:showSpineCloud(cb)
    local height = 1144
    local winsize = cc.Director:getInstance():getIFWinSize()
    local scale = winsize.height / height
    local function addCloudAndFadeIn()
        local guiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX - 2)
        local node = guiLayer:getChildByName("cloud")
        if node then
            local aniNode = self:createAnimationLocal('Spine/Paoku/paku_cloud', 'Paoku/sk_cloud_face')
            if not aniNode then
                aniNode = self:createAnimation("sk_cloud_face.atlas", "paku_cloud.json")
            end
            if not aniNode then
                if cb then  
                    cb()
                end
                return
            end
            aniNode:setScale(scale)
            aniNode:setPosition(winsize.width * 0.5, winsize.height * 0.5)
            node:addChild(aniNode)
            aniNode:setName("cloudAni")
            local spine = self:setAnimation(aniNode, "close", false, cb)
            spine:setTimeScale(1.5)
        end
	end

    local node = cc.Node:create()
    local guiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX - 2)
    local node = guiLayer:getChildByName("cloud")
    if not node then
        node = cc.Node:create()
        guiLayer:addChild(node)
        node:setName("cloud")
        local btn = cc.ControlButton:create()
        node:addChild(btn, 10)
        btn:setAnchorPoint(cc.p(0, 0))
        btn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "BG_tongyongtouming.png"), CCControlStateNormal);
        btn:setPreferredSize(cc.size(winsize.width, winsize.height))
    end

    addCloudAndFadeIn()
end

function PaoKuController:hideSpineCloud(cb)
    local guiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX - 2)
    local node = guiLayer:getChildByName("cloud")
    if node then
        local ani = node:getChildByName("cloudAni")
        if ani then
            local spine = self:setAnimation(ani, "open", false, function()
                node:removeFromParent()
                if cb then
                    cb()
                end
            end)
            spine:setTimeScale(1.5)
        end 
    end
end

function PaoKuController:removeSpineCloud(cb)
    local guiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX - 2)
    local node = guiLayer:getChildByName("cloud")
    if node then
        node:removeFromParent()
    end
    if cb then
        cb()
    end
end

function PaoKuController:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

function PaoKuController:createAnimationLocal(jsonName,atlasname)
    return Utils.createSpineLocal(jsonName,nil,atlasname)
end

function PaoKuController:setAnimation(spine, name, repeatForever, callback)
    if not spine then
        if callback then
            callback()
        end
        return
    end
    spine:setAnimation(0, name, repeatForever)
    spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
    if callback then
        local function spineEventComplete(event)
            if callback then
                callback()
            end
        end
        spine:registerSpineEventHandler(spineEventComplete, spEventType.SP_ANIMATION_COMPLETE)
    end
    return spine
end

return PaoKuController