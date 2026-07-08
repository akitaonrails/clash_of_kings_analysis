local DragonBattleMiniMapView = class("DragonBattleMiniMapView", PopupBaseView)

local MINIMAP_SCALE = 1
local MINIMAP_HD_SCALE = 1
local Title_Node_Tag = 9999
local TroopCountTag = 201
local TroopSprTag = 202

local margin = 20

function DragonBattleMiniMapView:create()
    local view = DragonBattleMiniMapView.new()
    if view:initView() then return view end
end

function DragonBattleMiniMapView:ctor()
    self.m_mapW = 0
    self.m_mapH = 0
    self.m_openBuildRecordFlag = false
    self.buildMap = {}
    self.blessData = {}

    self.blueAID = GlobalData:call("shared"):getProperty("obAId1") 
    self.redAID = GlobalData:call("shared"):getProperty("obAId2") 
    self.ctl = require("game.dragonBattle.DragonBattleOBController").getInstance()
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    self.m_dbCrystalCtrl = require("game.dragonBattle.DragonBattleCrystalController").getInstance()

    self.currentServerId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
    self._current_map_width = WorldController:call("getInstance"):getProperty("_current_map_width")
    self._current_map_height = WorldController:call("getInstance"):getProperty("_current_map_height")
    self._current_tile_count_x = WorldController:call("getInstance"):getProperty("_current_tile_count_x")
    self._current_tile_count_y = WorldController:call("getInstance"):getProperty("_current_tile_count_y")
end

function DragonBattleMiniMapView:initView()
    if self:init(true, 0) == false then return false end

    self:setHDPanelFlag(true)
    self:call("setOriginScale", true)
    CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonMinimap")
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ob_ui")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonMinimapNew")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonGlobal")
    CCLoadSprite:call("loadDynamicResourceByName", "worldCupMinimap")
    self:call("setModelLayerDisplay", false)
	self:call("setSwallowsTouches", true)
	self:call("setNeedCheckUpperAllAtOneceListenner", true)
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:call("setViewSwallowTouch", false)

    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)

    self.m_container = cc.Node:create()

    self.m_mapBatchNode = cc.Node:create()
    self.m_buildBatchNode = cc.Node:create()
    self.m_playerBatchNode = cc.Node:create()
    self.m_nameBatchNode = cc.Node:create()
    self.m_timeBatchNode = cc.Node:create()
    self.m_marchBatchNode = cc.SpriteBatchNode:create("foot64_ob.png")
    self.m_lockBatchNode = cc.Node:create()

    -- local frame = CCLoadSprite:call("loadResource", "icon_qibing.png")
    -- self.m_troopBatchNode = cc.SpriteBatchNode:createWithTexture(frame:getTexture())
    self.m_troopBatchNode = cc.Node:create()

    self.m_container:addChild(self.m_mapBatchNode)
    self.m_container:addChild(self.m_buildBatchNode, 1)
    self.m_container:addChild(self.m_nameBatchNode, 2)
    self.m_container:addChild(self.m_timeBatchNode, 3)
    self.m_container:addChild(self.m_marchBatchNode, 4)
    self.m_container:addChild(self.m_playerBatchNode, 5)
    self.m_container:addChild(self.m_troopBatchNode, 6)
     self.m_container:addChild(self.m_lockBatchNode, 7)

    self.m_viewPort = HFViewport:call("create")
	self.m_viewPort:call("setViewPortTarget", self.m_container)

    self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()
    if self.ipadLike then
        self.m_mapW = 1920
        self.m_mapH = 1400
    else
        self.m_mapW = 1920 * MINIMAP_SCALE
        if self.winSize.height < 1160 then
            self.m_mapH = 1160 * MINIMAP_SCALE
        else
            self.m_mapH = self.winSize.height
        end
    end

    self.viewCenterPoint = ccp(self.m_mapW / 2, self.m_mapH / 2)
    self.m_viewPort:call("setAllowZoom", false)
    self.m_viewPort:call("setZoomLimitationMin", 1.0)
    self.m_viewPort:call("setZoomLimitationMax", 1.0)
    self.m_viewPort:call("setWorldBound", cc.rect(0, 0, self.m_mapW, self.m_mapH))

    if self.ipadLike then
        self.m_container:setScale(1.5)
        self.m_viewPort:call("setZoomLimitationMin", 1.5)
        self.m_viewPort:call("setZoomLimitationMax", 1.5)
    end

    --居中
    local centerX = self.winSize.width / 2 - self.viewCenterPoint.x * self.m_container:getScale()
    local centerY = self.winSize.height / 2 - self.viewCenterPoint.y * self.m_container:getScale()
    self.m_container:setPosition(centerX, centerY)

    self:addChild(self.m_container)
    self:setAnchorPoint(ccp(0, 0))
    self:addChild(self.m_viewPort)

    self:addDBStatusBtn()
    self:addBackBtn()
    self:initDragonMap()

    self:setTag(HFVIEWPORT_VIEW_TAG)

    self.upNode = Drequire("game.dragonBattle.DragonBattleOBUpNode"):create()
    self.upNode:showMarchSelect(true)
    self:addChild(self.upNode)

    self.downNode = Drequire("game.dragonBattle.DragonBattleOBDownNode"):create()
    self:addChild(self.downNode)

    return true
end

function DragonBattleMiniMapView:initDragonMap()
    local arrAnchor = {ccp(1, 0), ccp(0, 0), ccp(1, 1), ccp(0, 1)}
    for i=1, 4 do
        local picStr = ""
        if tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
            picStr = string.format( "BG_WC_new_%d.png", i)
        else
            picStr = string.format( "BG_DBF_new_%d.png", i)
        end
        local spr = CCLoadSprite:createSprite(picStr)
        spr:setAnchorPoint(arrAnchor[i])
        spr:setPosition(self.viewCenterPoint)
        self.m_mapBatchNode:addChild(spr)
    end

    local sp = CCLoadSprite:createSprite("dark_screen.png")
    sp:setScaleX(7.7)
    sp:setScaleY(11.20)
    sp:setPosition(self.viewCenterPoint)
    self.m_mapBatchNode:addChild(sp)

    local sp = CCLoadSprite:createSprite("icon_landmark_5.png")
    sp:setColor(cc.c3b(255, 74, 97))
    sp:setPosition(self.viewCenterPoint.x - 819.5, self.viewCenterPoint.y + 65.8)
    self.m_mapBatchNode:addChild(sp)
    self:addLandmarkAni(0)

    local sp = CCLoadSprite:createSprite("icon_landmark_5.png")
    sp:setColor(cc.c3b(36, 122, 247))
    sp:setPosition(self.viewCenterPoint.x + 835.3, self.viewCenterPoint.y + 65.8)
    self.m_mapBatchNode:addChild(sp)
    self:addLandmarkAni(1)
    self:updateLandMark()
end

function DragonBattleMiniMapView:addDBStatusBtn()
    local recordNode = cc.Node:create()
    self:addChild(recordNode)

    if self.ipadLike then
        recordNode:setScale(2)
        recordNode:setPosition(self.winSize.width - 100, self.winSize.height - 500)
    else
        recordNode:setPosition(self.winSize.width - 50, self.winSize.height - 300)
    end
    
    self.m_dbRecordBtn = CCLoadSprite:call("createSprite", "new_iconBg.png")
    self.m_dbRecordBtn:setScale(0.8)

    local icon = CCLoadSprite:call("createSprite", "icon_junshixiangqing.png")
    icon:setPosition(0, 10)
    icon:setScale(0.8)

    local label = cc.Label:createWithSystemFont(getLang("5200277"), "Helvetica", 18, cc.size(0.0,0))
    label:setColor(cc.c3b(244, 204, 119))
    label:setPosition(0, -30)
    
    recordNode:addChild(self.m_dbRecordBtn)
    recordNode:addChild(icon)
    recordNode:addChild(label)

    if CCCommonUtilsForLua:isFunOpenByKey("dragon_record_on") then
        self.m_dbRecordBtn:setVisible(true)
        recordNode:setVisible(true)
    else
        self.m_dbRecordBtn:setVisible(true)
        recordNode:setVisible(true)
    end

    local dataNode = cc.Node:create()
    self:addChild(dataNode)

    if self.ipadLike then
        dataNode:setScale(2)
        dataNode:setPosition(self.winSize.width - 100, self.winSize.height - 700)
    else
        dataNode:setPosition(self.winSize.width - 50, self.winSize.height - 400)
    end
    
    self.m_dbDataBtn = CCLoadSprite:call("createSprite", "new_iconBg.png")
    self.m_dbDataBtn:setScale(0.8)

    local icon = CCLoadSprite:call("createSprite", "dragonDataBtn.png")
    icon:setPosition(0, 10)
    icon:setScale(0.8)

    local label = cc.Label:createWithSystemFont(getLang("52525385"), "Helvetica", 18, cc.size(0.0,0))
    label:setColor(cc.c3b(244, 204, 119))
    label:setPosition(0, -30)
    
    dataNode:addChild(self.m_dbDataBtn)
    dataNode:addChild(icon)
    dataNode:addChild(label)

    if CCCommonUtilsForLua:isFunOpenByKey("wa_data_on") then
        self.m_dbDataBtn:setVisible(true)
        dataNode:setVisible(true)
    else
        self.m_dbDataBtn:setVisible(true)
        dataNode:setVisible(true)
    end

    local mvpNode = cc.Node:create()
    self:addChild(mvpNode)

    if self.ipadLike then
        mvpNode:setScale(2)
        mvpNode:setPosition(self.winSize.width - 100, self.winSize.height - 900)
    else
        mvpNode:setPosition(self.winSize.width - 50, self.winSize.height - 500)
    end
    
    self.m_obMvpBtn = CCLoadSprite:call("createSprite", "new_iconBg.png")
    self.m_obMvpBtn:setScale(0.8)

    local icon = CCLoadSprite:call("createSprite", "dragonObMvpEntryIcon.png")
    icon:setPosition(0, 0)
    icon:setScale(0.8)

    local label = cc.Label:createWithSystemFont(getLang("9711067"), "Helvetica", 18, cc.size(0.0,0))
    label:setColor(cc.c3b(244, 204, 119))
    label:setPosition(0, -30)
    
    mvpNode:addChild(self.m_obMvpBtn)
    mvpNode:addChild(icon)
    mvpNode:addChild(label)
    if tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_DRAGON_BATTLE 
        and CCCommonUtilsForLua:isFunOpenByKey("wr_new_ob_mvp")
        and GlobalData:call("shared"):getProperty("obing") then
        self.m_obMvpBtn:setVisible(true)
        mvpNode:setVisible(true)
    else
        self.m_obMvpBtn:setVisible(false)
        mvpNode:setVisible(false)
    end

    self:addBlessNode(1)
    self:addBlessNode(2)
end

function DragonBattleMiniMapView:addBlessNode(index)
    local blessNode = cc.Node:create()
    self:addChild(blessNode)

    if self.ipadLike then
        blessNode:setScale(2)
        blessNode:setPosition(self.winSize.width - 100, self.winSize.height - 900 - 200 * index)
    else
        blessNode:setPosition(self.winSize.width - 50, self.winSize.height - 500 - 100 * index)
    end
    
    self["m_blessBtn" .. index] = CCLoadSprite:call("createSprite", "new_iconBg.png")
    self["m_blessBtn" .. index]:setScale(0.8)

    local icon = CCLoadSprite:call("createSprite", "icon_landmark_8.png")
    icon:setTag(1000)
    icon:setPosition(0, 0)
    icon:setScale(0.8)

    local label = cc.Label:createWithSystemFont(getLang("140087"), "Helvetica", 18, cc.size(0.0,0))
    label:setColor(cc.c3b(244, 204, 119))
    label:setPosition(0, -30)
    
    blessNode:addChild(self["m_blessBtn" .. index])
    blessNode:addChild(icon)
    blessNode:addChild(label)
    if tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_DRAGON_BATTLE 
        and CCCommonUtilsForLua:isFunOpenByKey("wr_new_ob_mvp")
        and GlobalData:call("shared"):getProperty("obing") then
        self["m_blessBtn" .. index]:setVisible(true)
        blessNode:setVisible(true)
    else
        self["m_blessBtn" .. index]:setVisible(false)
        blessNode:setVisible(false)
    end
end

function DragonBattleMiniMapView:addBackBtn()
    self.m_returnBtn = CCLoadSprite:createSprite("bnt_02.png")
    self:addChild(self.m_returnBtn)

    local btnSize = self.m_returnBtn:getContentSize()
    if self.ipadLike then
        self.m_returnBtn:setScale(2)
        self.m_returnBtn:setPosition(btnSize.width, 336)
    else
        self.m_returnBtn:setPosition(btnSize.width / 2, 168)
    end

    local btnSp = CCLoadSprite:createSprite("fanhui.png")
    if self.ipadLike then btnSp:setScale(2) end
    btnSp:setPosition(self.m_returnBtn:getPosition())
    self:addChild(btnSp)
end

function DragonBattleMiniMapView:updateAll()
    self:updateBuild()
    self:updateMember()
    self:updateMarch()
end

function DragonBattleMiniMapView:updateBuild()
    self.buildData = self.ctl:getBuildData()
    -- dump(self.buildData, "self.buildData", 10)
    if sizen(self.buildMap) == 0 then
        for _,  build in pairs(self.buildData) do
            local pointId = atoi(build.pointId)
            local allianceId = build.allianceId
            if pointId > 0 then
                local icon = CCCommonUtilsForLua:call("getPropById", build.buildId, "pic")
                local show = CCCommonUtilsForLua:call("getPropById", build.buildId, "show")
                local buildSp = CCLoadSprite:createSprite(icon .. ".png")
                buildSp:setScale(0.55)
                buildSp:setVisible(show~="0")
                self:addThing2Map(self.m_buildBatchNode, pointId, buildSp)

                local rateNode = cc.Node:create()

                local obtain = CCCommonUtilsForLua:call("getPropById", build.buildId, "obtain")
                local cityType = CCCommonUtilsForLua:call("getPropById", build.buildId, "type")

                local showObtain = obtain == "1" and show~="0"
                if showObtain then
                    local rateBg = CCLoadSprite:createSprite("frame_02png.png")
                    rateBg:setScaleX(1.3)
                    rateBg:setPositionY(-60)
                    
                    local rateTxt = cc.Label:createWithSystemFont("", "Helvetica", 34, cc.size(0.0,0))
                    rateTxt:setTag(666)
                    rateTxt:setPositionY(-60)

                    local rate = CCCommonUtilsForLua:call("getPropById", build.buildId, "point")
                    rateTxt:setString(getLang("9711001", rate))

                    rateNode:addChild(rateBg)
                    rateNode:addChild(rateTxt)
                    rateNode:setScale(0.55)
                    rateNode:setVisible(false)
                end

                local nameNode = cc.Node:create()
                local nameBg = CCLoadSprite:createSprite("frame_02png.png")
                nameBg:setScaleX(1.3)
                nameBg:setPositionY(55)

                local name = CCCommonUtilsForLua:call("getPropById", build.buildId, "name")
                local nameTxt = cc.Label:createWithSystemFont(getLang(name), "Helvetica", 34, cc.size(0.0,0))
                nameTxt:setTag(666)
                nameTxt:setPositionY(55)
                nameNode:addChild(nameBg)
                nameNode:addChild(nameTxt)
                nameNode:setScale(0.55)
                nameNode:setVisible(show~="0")

                if atoi(cityType) == WorldCityType.BessingTower
                or atoi(cityType) == WorldCityType.world_cup_blessing_tower then
                    self:setBlessData(build)
                    self:updateBless(buildSp, atoi(build.switch))
                elseif atoi(cityType) == WorldCityType.Crystal 
                    or atoi(cityType) == WorldCityType.Armory
                    or atoi(cityType) == WorldCityType.TrainingField 
                    or atoi(cityType) == WorldCityType.world_cup_crystal 
                    or atoi(cityType) == WorldCityType.world_cup_armory
                    or atoi(cityType) == WorldCityType.world_cup_training_field then
                        if atoi(build.npcCount) > 0 then
                            local sprNpc = CCLoadSprite:createSprite("DBSE_monster_icon_1.png")
                            sprNpc:setScale(0.3)
                            nameNode:addChild(sprNpc)
                            sprNpc:setTag(TroopSprTag)
                            sprNpc:setPosition(cc.p(-nameTxt:getContentSize().width/2-30, 60))
                            local pos = cc.p(nameTxt:getContentSize().width/2-5,55)
                            nameTxt:setPositionX(-5)
                            local num = CC_ITOA_K(atoi(build.npcCount))
                            self:createExtraLable(nameNode, num , pos, 0.6)
                        end
                end

                -- 士兵数量
                if build.totalSoldiers 
                    and tonumber(build.totalSoldiers) > 0 
                    and atoi(build.npcCount) <=0 then
                    local pos = cc.p(nameTxt:getContentSize().width/2-5,55)
                    nameTxt:setPositionX(-5)
                    local num = CC_ITOA_K(tonumber(build.totalSoldiers))
                    self:createExtraLable(nameNode, num , pos, 0.6)
                end
                
                local timeNode = cc.Node:create()
                local timeBg = CCLoadSprite:createSprite("building_time_bg.png")
                local timeBm = cc.Label:createWithSystemFont("", "Helvetica", 34, cc.size(0.0,0))
                timeBm:setTag(666)
                timeBm:setPositionY(-30)
                timeBg:setScale(1.4)
                timeBg:setPosition(-3, -38)
                timeNode:addChild(timeBg)
                timeNode:addChild(timeBm)
                timeNode:setScale(0.55)
                timeNode:setVisible(false)

                if showObtain then self:addThing2Map(self.m_timeBatchNode, pointId, rateNode) end
                self:addThing2Map(self.m_nameBatchNode, pointId, nameNode)
                self:addThing2Map(self.m_timeBatchNode, pointId, timeNode)
                local lockSpr = CCLoadSprite:createSprite("Common666_ICON_suo01.png")
                lockSpr:setScale(0.45)
                lockSpr:setVisible(build.stageLock and show~="0")
                self:addThing2Map(self.m_lockBatchNode, pointId, lockSpr, {x=-53,y=33})

                self.buildMap[build.pointId] = {}
                self.buildMap[build.pointId].build = buildSp
                self.buildMap[build.pointId].lockSpr = lockSpr
                self.buildMap[build.pointId].cityType = cityType
                self.buildMap[build.pointId].nameNode = nameNode 
                if showObtain then self.buildMap[build.pointId].rateNode = rateNode end
                self.buildMap[build.pointId].timeNode = timeNode
            end
        end
    end

    self:updateBuildDetail()
end

function DragonBattleMiniMapView:updateOneBuild(dict)
    local build = dictToLuaTable(dict)
    -- dump(build, "DragonBattleMiniMapView:updateOneBuild", 10)
    if build and build.pointId and self.buildMap[build.pointId] then
        local cityType = self.buildMap[build.pointId].cityType
        local buildData = self.buildData[build.pointId]
        local buildSp = self.buildMap[build.pointId].build
        local nameNode = self.buildMap[build.pointId].nameNode 
        local lblCount = nameNode:getChildByTag(TroopCountTag)
        local sprCount = nameNode:getChildByTag(TroopSprTag)
        self:updateBuildLock(build)

        local function setTotalSoldiers()
            if lblCount then
                if atoi(buildData.totalSoldiers) > 0 then
                    lblCount:setString(CC_ITOA_K(atoi(buildData.totalSoldiers)))
                else
                    lblCount:setString("")
                end
            else
                local nameTxt = nameNode:getChildByTag(666)
                if nameTxt then
                    local pos = cc.p(nameTxt:getContentSize().width/2-5,55)
                    nameTxt:setPositionX(-5)
                    local num = CC_ITOA_K(atoi(buildData.totalSoldiers))
                    self:createExtraLable(nameNode, num , pos, 0.6)
                end
            end
        end
        if atoi(cityType) == WorldCityType.BessingTower 
        or atoi(cityType) == WorldCityType.world_cup_blessing_tower then
            self:updateBless(buildSp, atoi(buildData.switch))
        elseif atoi(cityType) == WorldCityType.Crystal 
            or atoi(cityType) == WorldCityType.Armory
            or atoi(cityType) == WorldCityType.TrainingField 
            or atoi(cityType) == WorldCityType.world_cup_crystal 
            or atoi(cityType) == WorldCityType.world_cup_armory
            or atoi(cityType) == WorldCityType.world_cup_training_field then
                if sprCount then
                    sprCount:setVisible(atoi(buildData.npcCount)>0)
                end
                
                if atoi(buildData.npcCount) > 0 then
                    if lblCount then
                        lblCount:setString(CC_ITOA_K(atoi(buildData.npcCount)))
                    end
                else
                    setTotalSoldiers()
                end
        else
            setTotalSoldiers()
        end
    end
end

function DragonBattleMiniMapView:updateBuildDetail()
    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000

    for _, build in pairs(self.buildData) do
        local buildMapData = self.buildMap[build.pointId]
        if buildMapData then
            local campColor = self:getCampColor(build.allianceId)

            local remain = 0
            local showOccupy = false
            local showRate = false
            
            if build.state == "2" and build.occupyTime and atoi(build.occupyTime) - nowMillis > 0 then
                showOccupy = true
                remain = atoi(build.occupyTime) - nowMillis
            end

            if build.occupyTime and nowMillis - atoi(build.occupyTime) > 0 then
                showRate = true
            end

            buildMapData.timeNode:setVisible(showOccupy)

            local nameTxt = buildMapData.nameNode:getChildByTag(666)
            if showRate then
                nameTxt:setColor(campColor)
                buildMapData.build:setColor(campColor)
                self:updateBlessBtn(build.pointId, campColor)
            else
                nameTxt:setColor(self:getCampColor())
                buildMapData.build:setColor(self:getCampColor())
                self:updateBlessBtn(build.pointId, self:getCampColor())
            end
            
            local timeTxt = buildMapData.timeNode:getChildByTag(666)
            if timeTxt then 
                timeTxt:setString(tostring(math.floor(remain / 1000)))
                timeTxt:setColor(campColor) 
            end

            if buildMapData.rateNode then
                buildMapData.rateNode:setVisible(showRate)                

                local rateTxt = buildMapData.rateNode:getChildByTag(666)
                if rateTxt then rateTxt:setColor(campColor) end
            end
        end
    end
end

function DragonBattleMiniMapView:updateMember()
    local redMembers = self.ctl:getCampMembers(self.redAID)
    local blueMembers = self.ctl:getCampMembers(self.blueAID)

    self.m_playerBatchNode:removeAllChildren()

    for _, member in ipairs(redMembers) do
        local pointId = member.pointId
        local icon = CCLoadSprite:createSprite("ob_castle_red.png")
        icon:setScale(0.55)
        self:addThing2Map(self.m_playerBatchNode, pointId, icon)
    end

    for _, member in ipairs(blueMembers) do
        local pointId = member.pointId
        local icon = CCLoadSprite:createSprite("ob_castle_blue.png")
        icon:setScale(0.55)
        self:addThing2Map(self.m_playerBatchNode, pointId, icon)
    end 
end

function DragonBattleMiniMapView:updateMarch()
    self.marchData = self.ctl:getRallyMarchData()
    -- dump(self.marchData, "self.marchData", 10)
    self.m_marchBatchNode:removeAllChildren()
    self.m_troopBatchNode:removeAllChildren()

    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000

    for _, build in pairs(self.buildData) do
        local buildMapData = self.buildMap[build.pointId]
        if buildMapData then
            buildMapData.build:stopAllActions()
            buildMapData.build:setOpacity(255)
        end
    end

    for _, march in ipairs(self.marchData) do
        local sourceId = atoi(march.sourceId)
        local targetId = atoi(march.targetId)

        local show = false
        local marchStartTime = math.floor(atoi(march.marchStartTime) / 1000)
        local arriveTime = math.floor(atoi(march.arriveTime) / 1000)
        local isBackMarch = false
        if atoi(march.joinCount) == 0 and atoi(march.soldiers) == 0 then
            isBackMarch = true
        end
        if nowSec >= marchStartTime and nowSec < arriveTime and isBackMarch == false then show = true end
        if march.marchType == "0" and self.ctl.showPersonMarch == false then --个人行军
            show = false
        end

        if show and sourceId > 0 and targetId > 0 then
            local src = self:getMapPosByPointId(sourceId)
            src.y = src.y + margin
            local dst = self:getMapPosByPointId(targetId)
            dst.y = dst.y + margin
            local marchLine = CCLineBatchedSprite:call("createForLua", "foot64_ob.png", src, dst, 20, 10)
            local campColor = self:getCampColor(march.allianceId)
            marchLine:setColor(campColor)
            -- marchLine:SetClipVisible(1)
            self.m_marchBatchNode:addChild(marchLine)

            local total = arriveTime - marchStartTime
            local left = arriveTime - nowSec
            local percent = 1 - left / total

            local subx = dst.x - src.x
            local suby = dst.y - src.y
            local ps = src.x + subx * percent
            local py = src.y + suby * percent

            local moveTo = cc.MoveTo:create(left, dst)
            local troopNode = cc.Node:create()
            local troop = CCLoadSprite:createSprite("icon_qibing.png")
            troop:setAnchorPoint(ccp(0.5, 0))
            troop:setScale(0.7)
            troopNode:addChild(troop)
            troopNode:setPosition(ps, py - 5)
            troopNode:runAction(moveTo)

            -- 出征人数和出征士兵数
            if march.marchType == "0" then --个人行军
                if march.soldiers then
                    self:createExtraLable(troopNode, CC_ITOA_K(tonumber(march.soldiers)), cc.p(-25,-5), 0.3)
                end
                marchLine:setColor(cc.c3b(213,213,213))
                marchLine:setScaleX(0.3)
            else -- 联盟集结
                if march.joinCount and march.soldiers then
                    self:createExtraLable(troopNode, march.joinCount, cc.p(12,25), 0.3)
                    self:createExtraLable(troopNode, CC_ITOA_K(tonumber(march.soldiers)), cc.p(-25,-5), 0.3)
                end
            end
            
            if subx > 0 then troop:setFlipX(true) end
            self.m_troopBatchNode:addChild(troopNode)

            local buildMapData = self.buildMap[march.targetId]
            if buildMapData then
                local fadeout = cc.FadeOut:create(0.4)
                local fadein = cc.FadeIn:create(0.4)
                local seq = cc.Sequence:create(fadeout, fadein)
                local forever = cc.RepeatForever:create(seq)
                buildMapData.build:stopAllActions()
                buildMapData.build:runAction(forever)
            end
        end
    end
end

function DragonBattleMiniMapView:setBlessData(build)
    local index = -1
    for k, v in ipairs(self.blessData) do
        if v.pointId == build.pointId then
            index = k
            self.blessData[index].color = self:getCampColor(build.allianceId)
        end
    end
    if index == -1 then
        local des = self.dbs8Ctrl:getBlessingTowerBuffDes(atoi(build.pointId))
        local config = {pointId=build.pointId,des=des}
        table.insert( self.blessData, #self.blessData+1, config )

        table.sort( self.blessData, function (a, b)
            return atoi(a.pointId) < atoi(b.pointId)
        end )
    end
end

function DragonBattleMiniMapView:updateBlessBtn(pointId, color)
    for k, v in ipairs(self.blessData) do
        if v.pointId == pointId and self["m_blessBtn" .. k] then
            local parent = self["m_blessBtn" .. k]:getParent() 
            if parent and parent:getChildByTag(1000) then
                parent:getChildByTag(1000):setColor(color)
            end
        end
    end
end

function DragonBattleMiniMapView:updateBless(parent, switch)
    local aniNode = parent:getChildByTag(101)
    if switch == 1 then
        if aniNode then
            aniNode:setVisible(true)
        else
            aniNode = CCNode:create()
            aniNode:setTag(101)
            parent:addChild(aniNode)
            local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
            local json = rootPath .. "skinparticle/AngelArmyTraining.json"
            local atlas = rootPath .. "sk_AngelArmyTraining_face.atlas"
            if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
                local animationObj = IFSkeletonAnimation:call("create", json, atlas)
                if animationObj then
                    animationObj:setToSetupPose()
                    animationObj:setAnimation(0, "animation", true)
                    aniNode:addChild(animationObj)
                    animationObj:setScale(0.2)
                    animationObj:setPosition(ccp(47,40))
                end
            end
        end
    else
        if aniNode then
            aniNode:setVisible(false)
        end
    end
end

function DragonBattleMiniMapView:updateBuildLock(build)
    if build and build.pointId and self.buildMap[build.pointId] then
        local cityType = self.buildMap[build.pointId].cityType
        local buildData = self.buildData[build.pointId]
        local lockSpr = self.buildMap[build.pointId].lockSpr
        local show = CCCommonUtilsForLua:call("getPropById", buildData.buildId, "show")
        lockSpr:setVisible(buildData.stageLock and show~="0")
    end
end

function DragonBattleMiniMapView:addThing2Map(batchNode, pointId, icon, offset)
    pointId = atoi(pointId)
    if pointId > 0 then
        if not offset then offset={x=0,y=0} end
        local mapPos = self:getMapPosByPointId(pointId)
        mapPos.y = mapPos.y + margin + offset.y
        mapPos.x = mapPos.x + offset.x
        icon:setTag(pointId)
        icon:setPosition(mapPos.x, mapPos.y)
        batchNode:setZOrder(pointId)
        batchNode:addChild(icon)
    end
end

function DragonBattleMiniMapView:getMapPosByPointId(pointId)
    local pt = WorldController:call("getPointByIndex", pointId)
    local disPoint = ccp(0, 0)
    disPoint.x = pt.x - self._current_tile_count_x / 2
    disPoint.y = pt.y - self._current_tile_count_y / 2

    local worldPt = ccp(0, 0)
    worldPt.x = self._current_map_width / 2 + (disPoint.x - disPoint.y) * _tile_width / 2 
    worldPt.y = self._current_map_height / 2 - (disPoint.x + disPoint.y) * _tile_height / 2
    local mapPos = self:getPointByWorldPoint2(worldPt)
    return mapPos
end

function DragonBattleMiniMapView:getCampColor(allianceId)
    if self.redAID == allianceId then
        return cc.c3b(222, 52, 35)
    elseif self.blueAID == allianceId then
        return cc.c3b(69, 194, 225)
    else
        return cc.c3b(255, 255, 255)
    end
end

function DragonBattleMiniMapView:onEnterFrame()
    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000

    for _, march in ipairs(self.marchData or {}) do
        if math.floor(atoi(march.arriveTime) / 1000) == nowSec 
            or math.floor(atoi(march.marchStartTime) / 1000) == nowSec then
                self.ctl:requestOBMarchData(march.uuid)
            -- self:updateMarch()
            break
        end
    end

    self:updateBuildDetail()
end

function DragonBattleMiniMapView:onEnter()
    UIComponent:call("showPopupView", 5)
    
    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()
	
	local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", true)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", true)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
    end
    
    registerScriptObserver(self, self.updateAll, "DRAGON_OB_REFRESH")
    registerScriptObserver(self, self.updateMember, "DRAGON_OB_REFRESH_POINT")
    registerScriptObserver(self, self.updateBuild, "DRAGON_OB_REFRESH_BUILD")
    registerScriptObserver(self, self.updateMarch, "DRAGON_OB_REFRESH_MARCH")
    registerScriptObserver(self, self.updateOneBuild, "DRAGON_OB_REFRESH_ONE_BUILD")
    registerScriptObserver(self, self.updateLandMark, "DB_REFRESH_CRYSTAL")

    self:updateAll()
    self:onEnterFrame()
    self.entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
end

function DragonBattleMiniMapView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entryId)

    unregisterScriptObserver(self, "DRAGON_OB_REFRESH")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_POINT")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_BUILD")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_MARCH")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_ONE_BUILD")
    unregisterScriptObserver(self, "DB_REFRESH_CRYSTAL")

    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()

    local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", false)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", false)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end
end

function DragonBattleMiniMapView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_record_on") then
        self.m_openBuildRecordFlag = false
        for _, build in pairs(self.buildData or {}) do
            local buildMapData = self.buildMap[build.pointId]
            if buildMapData then
                if isTouchInsideVis(buildMapData.build, x, y) then
                    local dealy = cc.DelayTime:create(1.0)
                    local params = {}
                    params.isFromBuilding = true
                    params.index = atoi(build.pointId)
                    params.buildName = getLang(CCCommonUtilsForLua:call("getPropById", build.buildId, "name"))
                    local callback = function() 
                        self.m_openBuildRecordFlag = true
                        self:doClickDBRecordBtn(params) 
                    end
                    local func = cc.CallFunc:create(callback)
                    local seq = cc.Sequence:create(dealy, func)
                    self.m_dbRecordBtn:stopAllActions()
                    self.m_dbRecordBtn:runAction(seq)
                    return true
                end
            end
        end
    end

    return true
end

function DragonBattleMiniMapView:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        self.m_dbRecordBtn:stopAllActions()
        self.m_container:stopAllActions()
    end
end

function DragonBattleMiniMapView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self.m_dbRecordBtn:stopAllActions()
    if self.m_openBuildRecordFlag then return end

    SoundController:call("playEffects", Music_Sfx_click_button)

    if isTouchInsideVis(self.m_dbRecordBtn, x, y) then
        self:doClickDBRecordBtn()
    elseif isTouchInsideVis(self.m_dbDataBtn, x, y) then
        self:doClickDBDataBtn()
    elseif isTouchInsideVis(self.m_obMvpBtn, x, y) then
        self:doClickObMvpBtn()   
    elseif isTouchInsideVis(self.m_blessBtn1, x, y) then
        if self.blessData[1] and self.blessData[1].des then
            utils.showHelp(self.blessData[1].des, getLang("101552"))
        end
    elseif isTouchInsideVis(self.m_blessBtn2, x, y) then
        if self.blessData[2] and self.blessData[2].des then
            utils.showHelp(self.blessData[2].des, getLang("101552"))
        end
    elseif isTouchInsideVis(self.m_returnBtn, x, y) then
        self:doClickBackBtn() 
    else 
        local touchIndex = -1
        
        local bChildren = self.m_buildBatchNode:getChildren()
        for i = 1,#bChildren do
            if isTouchInsideVis(bChildren[i], x, y) then
                touchIndex = bChildren[i]:getTag()
                break
            end
        end

        if touchIndex == -1 then
            local pChildren = self.m_playerBatchNode:getChildren()
            for i = 1,#pChildren do
                if isTouchInsideVis(pChildren[i], x, y) then
                    touchIndex = pChildren[i]:getTag()
                    break
                end
            end
        end

        local pt = ccp(0, 0)
        local nodeSpace = self.m_container:convertToNodeSpace(ccp(x, y))
        if touchIndex ~= - 1 then
            pt = WorldController:call("getPointByIndex", touchIndex)
        else
            pt = self:getWorldPointByPoint(nodeSpace)
        end

        if WorldController:call("isInMap", pt.x, pt.y) then
            local instance = WorldMapView:call("instance")
            if instance then
                instance:call("removeCover")
                instance:call("gotoTilePoint", pt, self.currentServerId)

                local function callback() self:moveBack() end
                local func = cc.CallFunc:create(callback)
                local dst = ccp(-nodeSpace.x + self.winSize.width / 2, -nodeSpace.y + self.winSize.height / 2)

                self.m_viewPort:call("scrollTo", dst, func, true)
            end
        end     
    end
end

function DragonBattleMiniMapView:getWorldPointByPoint(pt)
    local rp = self:getRealPosByPoint(self.viewCenterPoint)
    local miniPtSub = ccp(pt.x - rp.x, pt.y - rp.y)
    local scale = self.ipadLike and MINIMAP_HD_SCALE or MINIMAP_SCALE
    
    miniPtSub.x = miniPtSub.x * self._current_map_width / 1920 * scale
    miniPtSub.y = miniPtSub.y * self._current_map_width / 1920 * scale
    
    miniPtSub.x = miniPtSub.x + self._current_map_width / 2
    miniPtSub.y = miniPtSub.y + self._current_map_height / 2
    local fp = self:getTileMapPointByViewPoint(miniPtSub)
    return fp
end

function DragonBattleMiniMapView:getPointByWorldPoint2(pt)
    local rp = ccp(0, 0)
    rp.x = pt.x - self._current_map_width / 2
    rp.y = pt.y - self._current_map_height / 2
    
    local miniPtSub = ccp(0, 0)
    local scale = self.ipadLike and MINIMAP_HD_SCALE or MINIMAP_SCALE
    
    miniPtSub.x = rp.x * 1920 * scale / self._current_map_width 
    miniPtSub.y = rp.y * 1920 * scale / self._current_map_width  
    
    local minPt = ccp(0, 0)
    local rpp = self:getRealPosByPoint(self.viewCenterPoint)
    minPt.x = miniPtSub.x + rpp.x
    minPt.y = miniPtSub.y + rpp.y

    return minPt
end

function DragonBattleMiniMapView:getRealPosByPoint(pt)
    local disPoint = ccp(0, 0)
    disPoint.x = pt.x - self.viewCenterPoint.x
    disPoint.y = pt.y - self.viewCenterPoint.y

    local rp = ccp(0, 0)
    rp.x = self.viewCenterPoint.x + (disPoint.x - disPoint.y) * _tile_width / 2
    rp.y = self.viewCenterPoint.y + (disPoint.x + disPoint.y) * _tile_height / 2
    return rp
end

function DragonBattleMiniMapView:getTileMapPointByViewPoint(viewPoint)
    local disPoint = ccp(0, 0)
    disPoint.x = viewPoint.x - self._current_map_width / 2
    disPoint.y = viewPoint.y - self._current_map_height / 2
    local x = disPoint.x / _tile_width * 2
    local y = disPoint.y / _tile_height * 2
    local a = x - y
    local b = -x - y

    if a > 0 then
        a = (a + 1) / 2
    elseif a < 0 then
        a = (a - 1) / 2
    end

    if b > 0 then
        b = (b + 1) / 2
    elseif b < 0 then
        b = (b - 1) / 2
    end

    a = math.floor(a)
    b = math.floor(b)
    return ccp(math.floor(self._current_tile_count_x / 2) + a, math.floor(self._current_tile_count_y / 2) + b)
end

function DragonBattleMiniMapView:moveBack()
    local s = 6.0
    local time = 0.4

    local x, y = self.m_container:getPosition()
    local pt = ccp(x - self.winSize.width / 2, y - self.winSize.height / 2)
    pt.x = pt.x * s + self.winSize.width / 2
    pt.y = pt.y * s + self.winSize.height / 2
    
    local moveTo = cc.MoveTo:create(time, pt)
    local scaleTo = cc.ScaleTo:create(time, s)
    local spawn = cc.Spawn:create(moveTo, scaleTo)
    local function close() self:call("closeSelf") end
    local func = cc.CallFunc:create(close)
    local seq = cc.Sequence:create(spawn, func)

    self.m_container:stopAllActions()
    self.m_container:runAction(seq)
end

function DragonBattleMiniMapView:doClickDBRecordBtn(params)
    
	local view = Drequire("game.dragonBattle.DragonBattleRecordView"):create(params)
    if view then
        view:setInOtherView()
        self:addChild(view)
    end
end

function DragonBattleMiniMapView:doClickDBDataBtn()
    -- local view = Drequire("game.dragonBattle.DragonBattleDataComparisonView"):create()
	-- if view then PopupViewController:addPopupView(view) end
    local view = Drequire("game.dragonBattle.S10.command.DragonBattleCommandDataView"):create()
    PopupViewController:addPopupView(view)
end

function DragonBattleMiniMapView:doClickObMvpBtn()
    local view = Drequire("game.dragonBattle.DragonBattleObMvpCmpView"):create()
	if view then PopupViewController:addPopupView(view) end
end


function DragonBattleMiniMapView:doClickBackBtn()
    -- self:call("closeSelf")
    PopupViewController:call("removeLastPopupView")
end

function DragonBattleMiniMapView:createExtraLable(parent, str, pos, scale)
    local lbl = cc.LabelBMFont:create(str, "pve_fnt_title.fnt")
    lbl:setScale(scale)
    lbl:setAnchorPoint(cc.p(0, 0.5))
    parent:addChild(lbl)
    lbl:setPosition(pos)
    lbl:setTag(TroopCountTag)
end

function DragonBattleMiniMapView:addLandmarkAni(index)
	local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "crystalqizi.json"
    local _spineAtlas = _rootPath .. "sk_crystalqizi.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local ani = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if ani then
            local aniName = "ani_1blue"
            ani:setPosition(self.viewCenterPoint.x + 835.3, self.viewCenterPoint.y + 65.8)
            if index==0 then
                aniName = "ani_2red"
                ani:setPosition(self.viewCenterPoint.x - 819.5, self.viewCenterPoint.y + 65.8)
            end
            ani:setAnimation(0, aniName, false)
            ani:setVisible(false)
            ani:setTag(index+10000)
            self.m_mapBatchNode:addChild(ani)
        end
    end
end

function DragonBattleMiniMapView:updateLandMark()
    for i=0, 1 do
        local dBFBuilding = self.ctl:getBuildData()
        local have = self.m_dbCrystalCtrl:checkLandMarkByIndex({index=i}, dBFBuilding)
        local aniObj = self.m_mapBatchNode:getChildByTag(i+10000)
        if aniObj then
            aniObj:setVisible(have)
        end
    end
end
                        
return DragonBattleMiniMapView
