local newLoadingui = class("newLoadingui", function()
    return cc.Layer:create()
end)

function newLoadingui:create(parent, loadingId)
    local layer = newLoadingui.new()
    return layer:init(parent, loadingId)
end

function newLoadingui:init( parent, loadingId)
    -- dump(loadingId,"newLoadingui:init 11111111111111~~~~~~~~~~~`")
    local curLanguage = LocalController:call("getLanguageFileName")
    if curLanguage == "zh_CN" then
        curLanguage = "CN"
    elseif curLanguage == "zh_TW" then
        curLanguage = "TW"
    else
        curLanguage = string.upper(curLanguage)
    end
    -- dump(curLanguage, "curLanguage is: ")
    local md5Key = "iosmd5"
    if (isAndroid()) then
        md5Key = "androidmd5"
    end
    local loadingConfig = CCCommonUtilsForLua:getPropDictByIdGroup("lualoadingui", loadingId)
    -- dump(loadingConfig, "loadingConfig is: ")
    local loadingMd5 = loadingConfig[md5Key]

    local defaultKey = "default"
    local defaultMD5 = ""
    local pos = string.find(loadingMd5, defaultKey)
    if pos and pos > 0 then
        local tmp = string.split(loadingMd5, "|")
        local nationTbl = {}
        for index , group in pairs(tmp) do
            local ctrTbl = string.split(group, ";")
            nationTbl[ctrTbl[1]] = ctrTbl[2]
        end

        for cty_key, md5 in pairs(nationTbl) do
            if cty_key == "default" then
                defaultMD5 = md5
            else
                local pos = string.find(cty_key, curLanguage)
                if pos and pos > 0 then
                    defaultKey = cty_key
                    defaultMD5 = md5
                    break
                end
            end
        end
    else
        defaultMD5 = loadingMd5
    end
    -- dump(defaultKey, "defaultKey is: ")
    -- dump(defaultMD5, "defaultMD5 is: ")
    if defaultMD5 == "" then
        -- dump("newLoadingui:init defaultMD5 is false~~~~~~~~~~~`")
        return false
    end
        
    local theNewKey = string.join("", loadingId, "_", defaultKey, "_face")

    DynamicResourceController2:call("initFunPackResource", theNewKey, defaultMD5, 0)
    if not DynamicResourceController2:call("checkDynamicResource", theNewKey) then
        -- dump(theNewKey, "checkDynamicResource theNewKey is not iexst")
        return false
    end
       --test
    CCLoadSprite:call("loadDynamicResourceByName", theNewKey)
    local pngName = string.join("", loadingId, "_", defaultKey, ".png")
    local winsize = cc.Director:getInstance():getWinSize()

    local loadingStr = cc.UserDefault:getInstance():getStringForKey("loading_str", "")
    if loadingStr ~= "" then
        local name = self:getConfigLoadingSpName(loadingStr)
        if name ~= "" then
            pngName = name
        end
    end
    
    --添加背景图

    local man = CCLoadSprite:call("createSprite", pngName)
    local mansize = man:getContentSize()
    local sX = winsize.width / mansize.width
    local sY = winsize.height / mansize.height
    local scaleNum = sX > sY and sX or sY

    local anchorY = tonumber(loadingConfig.anchor)
    local parAnchorY = tonumber(loadingConfig.parAnchorY) or 0
    if anchorY then
        -- 走配置的anchor
        man:setAnchorPoint(cc.p(0.5, anchorY))
        local padOffsetY = 0
        if CCCommonUtilsForLua:isPad() then
            padOffsetY = padOffsetY + (tonumber(loadingConfig.padOffsetY) or 0) * padOffsetY
        end
        man:setPosition(cc.p(winsize.width * 0.5, winsize.height * anchorY + padOffsetY))
    else
        parAnchorY = 0
        man:setAnchorPoint(cc.p(0.5, 0.5))
        man:setPosition(cc.p(winsize.width * 0.5, winsize.height * 0.5))
        if mansize.width ~= 900 or mansize.height ~= 1136 then
            parAnchorY = 0.5
        end
    end
    man:setScale(scaleNum)
    self:addChild(man)

    --添加动画
    self.parNode = cc.Node:create()
    self.parNode:setScale(scaleNum)
    self:addChild(self.parNode)
    self.parNode:setPosition(cc.p(winsize.width * 0.5, winsize.height * parAnchorY))
    self:createFace(theNewKey)

    --添加标题图
    local sfName = loadingId.."_title.png"
    local sf = CCLoadSprite:call("getSF",sfName)
    if sf then
        local titleSpr = CCLoadSprite:call("createSprite", sfName)
        titleSpr:setScale(scaleNum)
        self:addChild(titleSpr)
        titleSpr:setAnchorPoint(ccp(0.5,1))
        local dis_y = CCCommonUtilsForLua:call("checkBeIphoneX") and 75 or 50
        titleSpr:setPosition(ccp(winsize.width * 0.5,winsize.height - dis_y))
    end

    -- local logo = CCLoadSprite:call("createSprite", "logo.png")
    local logo
    local logoName = "logo.png"
    local lan = CCCommonUtilsForLua:call("getLanguage")
    if lan == "zh_CN" or lan == "zh_TW" then
        -- logo = CCLoadSprite:call("createSprite", "logo_only.png")
        logoName = "logo_only.png"
        logo = utils.getSafeSprite(string.join("", loadingId, "_", logoName), logoName)
    elseif lan == "vi" then
        CCLoadSprite:call("doResourceByCommonIndex", 7, true)
        logo = CCLoadSprite:call("createSprite", "logo_vietnam.png")
    else
        logo = utils.getSafeSprite(string.join("", loadingId, "_", logoName), logoName)
    end
    logo:setAnchorPoint(cc.p(0.5, 0))
    logo:setPosition(cc.p(winsize.width * 0.5, 180))
    if CCCommonUtilsForLua:isPad() then
        logo:setScale(0.7)
    end
    --is_hide_logo控制是否隐藏logo(只有0配置展示)
    local showLogo = loadingConfig.is_hide_logo and loadingConfig.is_hide_logo == "0" or false
    logo:setVisible(showLogo)
    self:addChild(logo)
    parent:addChild(self)
    if loadingConfig.is_new_pro == "1" then
        -- is_new_pro 新进度条
        self:addLoadingBar(parent,loadingId)
    end

    if pngName == "newLoading_1.png" then
        logo:setVisible(false)
        local spLogo = CCLoadSprite:createSprite("logo_newLoading_1.png")
        if spLogo then
            self:addChild(spLogo)
            spLogo:setPosition(winsize.width / 2, winsize.height - 200)
        end
    end
   
    return true
end

function newLoadingui:getAvatarConfigData(configName)
    self.m_configName = configName
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local configFilePath = self.rootPath.."skinparticle/"..self.m_configName..".config"
    local configDataFile = io.open(configFilePath, "r")
    local config = {}
    if configDataFile then
        local configLineContent = configDataFile:read()
        while(configLineContent) do
            local tbl = string.split(configLineContent, "=")
            config[tbl[1]] = tbl[2]
            configLineContent = configDataFile:read()
        end
        io.close(configDataFile)
    end
    -- dump(config, " getConfig["..self.m_configName.."] is: ")
    self.m_configData = config
    if table_is_empty(config) then
        return false
    end
    return true
end

function newLoadingui:getConfigLoadingSpName(loadingStr)
    local serverId = cc.UserDefault:getInstance():getStringForKey("server_id_loading", "")
    if serverId == "" then
        return ""
    end
    serverId = tonumber(serverId)

    local vec = string.split(loadingStr, "|")
    for _, value in ipairs(vec) do
        local arr = string.split(value, ";")
        if #arr == 2 then
            local rangeStr = arr[1]
            local imageName = arr[2]
            
            -- 判断是否匹配
            local isMatch = false
            if string.find(rangeStr, "-") then
                -- 范围匹配
                local rangeParts = string.split(rangeStr, "-")
                if #rangeParts >= 2 then
                    local startZ = tonumber(rangeParts[1])
                    local endZ = tonumber(rangeParts[2])
                    isMatch = (serverId >= startZ and serverId <= endZ)
                end
            else
                -- 精确匹配
                isMatch = (tonumber(rangeStr) == serverId)
            end
            
            if isMatch == true then
                return imageName
            end
        end 
    end

    return ""
end

function newLoadingui:createFace(configName)
-- parcnt=2
-- par1=icedragon_0,150,50,1,0
-- par2=icedragon_1,100,60,1,0
-- skeletoncnt=1
-- skeleton1=face_iceDragon_wai,sk_face_iceDragon_wai,dj,130,60,1
-- isMonster=1
-- hideNative=1
    if not self:getAvatarConfigData(configName) then 
        dump(configName, "fail to read cfg data+++")
        return 
    end
    local config = self.m_configData
    local mainPos = {0, 0}
    local cfgName = string.lower(self.m_configName)
    local skeletoncnt = tonumber(config["skeletoncnt"]) or 0
    for i =1, skeletoncnt do
        local info = config["skeleton"..i]
        if info then
            local tbl = string.split(info, ",")
            if #tbl > 3 then
                mainPos[1] = tonumber(tbl[4]) or 0
                mainPos[2] = tonumber(tbl[5]) or 0
                local skin_file = self.rootPath .. tbl[2].. ".atlas" 
                local skin_json = self.rootPath .. "/skinparticle/"..tbl[1]..".json"
                local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
                if animationObj then
                    -- dump("success to create animation+++")
                    self.animationObj = animationObj
                    self.parNode:addChild(animationObj)
                    animationObj:setAnimation(0, tbl[3], true)
                    animationObj:setContentSize(cc.size(9999, 9999))
                    animationObj:setPosition(cc.p(mainPos[1],mainPos[2]))
                end
            end
        end
    end

    local parcnt = tonumber(config["parcnt"]) or 0
    for i = 1, parcnt do
        local info = config["par"..i]
        if info then
            local tbl = string.split(info, ",")
            -- 字段内容与其余皮肤保持一致
            -- ：粒子名称,坐标X,Y,是否在上面,是否在本地
            -- 是否在上面 暂时不需要
            local parPath = ""
            local particle = nil
            if tbl[5] == "1" then       -- "1"在本地
                particle = ParticleController:call("createParticle", tbl[1])
            else
                local path =self.rootPath.. "skinparticle/" .. tbl[1]
                particle = ParticleController:call("createParticleForLua", path)
            end
            if particle then
                particle:setPosition(cc.p(mainPos[1] + tbl[2], mainPos[2] + tbl[3]))
                particle:setContentSize(cc.size(9999, 9999))
                self.parNode:addChild(particle)
            end
        end
    end
end
function newLoadingui:hideOldLoadingBar(m_proNode)
    if not m_proNode then
        return 
    end
    local tempNode = m_proNode:getChildByName("m_barClipNode")
    if tempNode then
        tempNode:setVisible(false)
    end
    local tempNode1 = m_proNode:getChildByName("m_clipNode")
    if tempNode1 then
        tempNode1:setVisible(false)
    end
    local tempNode2 = m_proNode:getChildByName("loadingBarBG")
    if tempNode2 then
        tempNode2:setVisible(false)
    end
    local tempNode3 = m_proNode:getChildByName("loadingBar")
    if tempNode3 then
        tempNode3:setVisible(false)
    end
    local tempNode4 = m_proNode:getChildByName("tmpSpr")
    if tempNode4 then
        tempNode4:setVisible(false)
    end
    local tempNode5 = m_proNode:getChildByName("m_headParticleNode")
    if tempNode5 then
        tempNode5:setVisible(false)
    end
    local tempNode6 = m_proNode:getChildByName("fixProRedBar")
    if tempNode6 then
        tempNode6:setVisible(false)
    end
end
function newLoadingui:addLoadingBar(parent,loadingId)
    local parentScene = parent:getParent()
    if not parentScene then
        return
    end
    local m_proNode = parentScene:getChildByName("m_proNode")
    if not m_proNode   then
        return
    end
    self:hideOldLoadingBar(m_proNode)
    local barNode = Drequire("game.loading.newLoadingBar"):create(loadingId)
    m_proNode:addChild(barNode)
    local size = cc.Director:getInstance():getIFWinSize()
    local scale = 1
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        scale = 2
    end
    barNode:setPosition(ccp(size.width/2,70*scale))
    barNode:setScale(scale)
end
return newLoadingui