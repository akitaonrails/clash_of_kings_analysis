--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          缩略地图                                             *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarMinimapView = class("DBTerritorialWarMinimapView", PopupBaseView)
local MINIMAP_SCALE = 1

DBTerritorialWarMinimapView.BuildTitleType = {-- 0建筑名;1建筑每分钟获取;2积分对比
    NAME                = 0,        
    BUILD_SCORE_GET     = 1,        
    BUILD_SCORE_VS      = 2,         
}

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:create()
    local view = DBTerritorialWarMinimapView.new()
    if view:initView() then return view end
end

 --[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:ctor()
    self.m_mapW                = 0
    self.m_mapH                = 0
    self.buildMap              = {}
    self.blessData             = {}
    self.m_openBuildRecordFlag = false
    self.leftTime              = 0

    CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face2")

    self.currentServerId       = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
    self._current_map_width    = WorldController:call("getInstance"):getProperty("_current_map_width")
    self._current_map_height   = WorldController:call("getInstance"):getProperty("_current_map_height")
    self._current_tile_count_x = WorldController:call("getInstance"):getProperty("_current_tile_count_x")
    self._current_tile_count_y = WorldController:call("getInstance"):getProperty("_current_tile_count_y")
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:initView()
    if self:init(true, 5) == false then 
        return false 
    end

    registerScriptObserver(self, self.updateTerritorialWarMiniMapData, "updateDBTerritorialWarMiniMapData")
    DBTerritorialWarController.getInstance():getMiniMapInfo()
    DBTerritorialWarController.getInstance():setMiniMapShowState(true)

    self:setHDPanelFlag(true)
    self:call("setOriginScale", true)
    CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face3")
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ob_ui")

    self:call("setModelLayerDisplay", false)
	self:call("setSwallowsTouches", true)
	self:call("setNeedCheckUpperAllAtOneceListenner", true)
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:call("setViewSwallowTouch", false)

    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)

    local bgLayer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255), self.winSize.width, self.winSize.height)
	self:addChild(bgLayer)

    self.m_container         = cc.Node:create()

    self.m_mapBatchNode      = cc.Node:create()
    self.m_buildBatchNode    = cc.Node:create()
    self.m_nameBatchNode     = cc.Node:create()
    self.m_carrLineBatchNode = cc.Node:create()
    self.m_carrBatchNode     = cc.Node:create()
    self.m_buildTipBatchNode = cc.Node:create()
    self.m_crystalBatchNode  = cc.Node:create()

    self.m_container:addChild(self.m_mapBatchNode         )
    self.m_container:addChild(self.m_buildBatchNode,    1 )
    self.m_container:addChild(self.m_crystalBatchNode,  2 )
    self.m_container:addChild(self.m_nameBatchNode,     3 )
    self.m_container:addChild(self.m_carrLineBatchNode, 4 )
    self.m_container:addChild(self.m_carrBatchNode,     5 )
    self.m_container:addChild(self.m_buildTipBatchNode, 6 )

    self.m_viewPort = HFViewport:call("create")
	self.m_viewPort:call("setViewPortTarget", self.m_container)

    self.m_mapW = 1920
    self.m_mapH = self.winSize.height

    self.viewCenterPoint = ccp(self.m_mapW / 2, self.m_mapH / 2)
    self.m_viewPort:call("setAllowZoom", false)
    self.m_viewPort:call("setZoomLimitationMin", 1.0)
    self.m_viewPort:call("setZoomLimitationMax", 1.0)
    self.m_viewPort:call("setWorldBound", cc.rect(0, 0, self.m_mapW, self.m_mapH))
    -- self.m_viewPort:setPositionY(-1)

    --居中
    local centerX = self.winSize.width  / 2 - self.viewCenterPoint.x * self.m_container:getScale()
    local centerY = self.winSize.height / 2 - self.viewCenterPoint.y * self.m_container:getScale()
    self.m_container:setPosition(centerX, centerY)

    self:addChild(self.m_container)
    self:setAnchorPoint(ccp(0, 0))
    self:addChild(self.m_viewPort)

    self:addStatusBtn()
    self:addDBStatusBtn()
    self:addBackBtn()
    self:initMap()

    self:setTag(HFVIEWPORT_VIEW_TAG)
    return true
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:onEnter()
    registerScriptObserver(self, self.drawCarrLine, "DBTerritorialWarInfoWithRouteChange")
    registerScriptObserver(self, self.TerritorialWarMiniMapGuideMovemap, "DBTerritorialWarMiniMapGuideAni")
    registerScriptObserver(self, self.TerritorialWarMiniMapGuideMovemap, "DBTerritorialWarMiniMapGuideMovemap")
    registerScriptObserver(self, self.updateBuild, "DBTW_REFRESH_BUILD")
    registerScriptObserver(self, self.updateMiniMapBar, "DBTW_REFRESH_MINIMAPBAR")
    registerScriptObserver(self, self.updateBuildCrystalSpr, "DB_REFRESH_CRYSTAL")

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
end

 --[[********************************************************************************************
 * TerritorialWarMiniMapGuideAni -- 在对应建筑上播放引导动画                                       *
 *                                  para2                                                      *
 *                                  BigEvent;animation;4;11111,22222,33333,44444               *
 *                                  播放的动画文件名，动画名，动画时长，最后是用                       *
 *                                  逗号区分的，建筑id，配上的，会在建筑id的位置播放动画。可播放多个     *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:TerritorialWarMiniMapGuideAni(dict)
    local guideId = dict:valueForKey("guideId"):getCString()
    if guideId == nil then 
        return
    end

    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","guide",guideId,"para2")
    para2 = string.split(para2,";")
    local buildIds = string.split(para2[4],",")
    for _, v in pairs(buildIds) do
        if self.buildPointMap[v] ~= nil then 
            local skinName = para2[1]
            local ani =  Utils.createSpine(skinName,para2[2])
            if ani then 
                ani:setPosition(self.buildPointMap[v])
                self.m_buildBatchNode:addChild(ani)
                local function playEnd()
                    if ani then
                        ani:removeFromParent()
                    end
                end
                local delaytime = not string.isNilOrEmpty(para2[3]) and tonumber(para2[3]) or 4
                runTimeDelayFunc(self.m_buildBatchNode, playEnd, delaytime)
            end
        end
    end
end

 --[[********************************************************************************************
 * TerritorialWarMiniMapGuideMovemap -- 引导移动小地图                                            *
 *                                      para2="0,0;1,0;4;"                                      *
 *                                      起始位置，目标位置，移动时间。起始位置和目标位置，均为百分比。    *
 *                                      para2="_;1,0;4;" 表示不重置当前起始位置                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:TerritorialWarMiniMapGuideMovemap(dict)
    local guideId = dict:valueForKey("guideId"):getCString()
    if guideId == nil then 
        return
    end

    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","guide",guideId,"para2")
    para2 = string.split(para2,";")
    if para2[1] ~= "_" then 
        local xy = string.split(para2[1],",")
        local startX = self.winSize.width  * tonumber(xy[1]) - self.viewCenterPoint.x * self.m_container:getScale()
        self.m_container:setPositionX( startX )
    end
    local targetXY = string.split(para2[2],",")
    local targetX  = self.winSize.width  * tonumber(targetXY[1]) - self.viewCenterPoint.x * self.m_container:getScale()
    local targetY  = self.m_container:getPositionY()
    local moveto = cc.MoveTo:create( tonumber(para2[3]), ccp(targetX, targetY))
	self.m_container:runAction(moveto)
end

 --[[********************************************************************************************
 * updateTerritorialWarMiniMapData -- 小地图数据变更，根据数据 刷新小地图界面                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:updateTerritorialWarMiniMapData()
    local data = DBTerritorialWarController.getInstance().miniMapInfo

    self.buildPointMap = {} --存储建筑的在小地图的坐标，给马车线使用

    -- campId 阵营0 红 1 蓝
    -- ui 左侧（1）蓝色，右侧（0）红
    -- ui命名和数据命名相反
    if data.teamInfo[1].campId == DBTerritorialWarController.CampType.RED then 
        team1data = data.teamInfo[1]
        team2data = data.teamInfo[2]
    else
        team1data = data.teamInfo[2]
        team2data = data.teamInfo[1]
    end

    self.m_redName:setString(team1data.serverId .. "# (" .. team1data.abbr .. ")")
    self.m_redScore:setString(CC_CMDITOA(atoi(team1data.teamScore)))
    self.m_redNum:setString(team1data.userNum)
    self.m_redRally:setString(team1data.superArmyTimes)

    self.m_blueName:setString(team2data.serverId .. "# (" .. team2data.abbr .. ")")
    self.m_blueScore:setString(CC_CMDITOA(atoi(team2data.teamScore)))
    self.m_blueNum:setString(team2data.userNum)
    self.m_blueRally:setString(team2data.superArmyTimes)

    --处理小地图上的建筑
    local s = self.m_mapBatchNode:getContentSize()
    local campId_1_BuildNum = 0
    local campId_2_BuildNum = 0
    for _, b in pairs(data.buildingInfo) do
        local spr = CCLoadSprite:createSprite(self:getBuildingPic(b.buildingId))
        local p = self:getBuildPos(b)
        spr:setAnchorPoint(cc.p(0.5, 0.5 ))
        spr:setScale( 0.5 )
        spr:setPosition( p )
        self.buildPointMap[b.buildingId] = p
        spr.mapPoint = ccp( tonumber(b.x), tonumber(b.y) )
        if b.occupyCampId == DBTerritorialWarController.CampType.RED then --红方
            spr:setColor(cc.c3b(255, 87, 94))
            campId_1_BuildNum = campId_1_BuildNum + 1
        elseif b.occupyCampId == DBTerritorialWarController.CampType.BLUE then --蓝方
            spr:setColor(cc.c3b(0, 230, 255))
            campId_2_BuildNum = campId_2_BuildNum + 1
        end
        local bTag = tonumber(b.buildingId)
        spr:setTag(bTag)
        self.m_buildBatchNode:addChild(spr)
       
        --处理建筑上的文本
        self:updBuildingTitle(b.buildingId)
        local bTitleDescNode = self.m_nameBatchNode:getChildByTag(tonumber(b.buildingId))
        if bTitleDescNode then
            self:addBuildingExtNode(bTitleDescNode, tonumber(b.pointId), b.buildingId)
        end   

        self:updateBuildCrystalSpr(true)
    end

    self.m_redOccupy:setString(campId_1_BuildNum)
    self.m_blueOccupy:setString(campId_2_BuildNum)

    -- dump(data.userPointInfo, "data.userPointInfo:")--data.ownerTeamInfo
    for _,v in pairs(data.userPointInfo) do 
        local spr = self:getPlayerSpr(v.uid, v.isLeader)
        local p = self:getBuildPos(v)
        spr:setPosition( p )
        spr.mapPoint = ccp( tonumber(v.x), tonumber(v.y) )
        self.m_buildBatchNode:addChild(spr)
    end
    
    --处理倒计时
    self.leftTime = tonumber(data.endTime)/1000 - getTimeStamp()
    self.m_timeTxt:setString(CC_SECTOA(self.leftTime))
    if self.leftTime > 0 then 
        self.m_entry = scheduleLuaScriptFunc(self, self.updateLeftTime)
    end

    self:drawCarrLine()
    registerScriptObserver(self, self.drawCarrLine, "MSG_DBTERRITORIALWAR_UPDATE_CARR_DATA_FOR_MINIMAP")
end

local tipmini_tag = 7337
--[[********************************************************************************************
 * updateBuild -- 更新建筑                                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:updateBuild(dict)
    local data = dictToLuaTable(dict)
    if data == nil then 
		return 
	end
    local tipsType = data.tipsType
    local buildingId = tipsType == 0 and data.param or data.buildingId
    local bTag = atoi(buildingId)
    -- 建筑阵营归属
    if self.m_buildBatchNode then
        local spr = self.m_buildBatchNode:getChildByTag(bTag)
        local buildData = DBTerritorialWarController.getInstance():getBuildDataById(buildingId)
        if spr and buildData then
            local campColor =  DBTerritorialWarController.getInstance():getCampColor(buildData.occupyCampId)
            spr:setColor(campColor)
        end
    end
    -- 建筑比分
    if self.m_nameBatchNode and self.m_nameBatchNode:getChildByTag(bTag) then
        self:updBuildingTitle(buildingId)
    end
    -- 更新小地图提示[水晶/建筑提示]
    local p =  self.buildPointMap and self.buildPointMap[buildingId] or nil
    Drequire("game.dragonBattle.S11DBTerritorialWar.view.DBTerritorialWarFlyTipsNode"):create(buildingId, data, self.m_buildTipBatchNode, tipmini_tag, p)    
end

-- 更新顶栏信息
function DBTerritorialWarMinimapView:updateMiniMapBar()
    local blueCampScore = DBTerritorialWarController.getInstance():getCampScore(DBTerritorialWarController.CampType.BLUE) 
    local redCampOccupy,blueCampOccupy = DBTerritorialWarController.getInstance():getCampOccupy() 
    self.m_blueScore:setString(blueCampScore)
    self.m_blueOccupy:setString(tostring(blueCampOccupy))
    local redCampScore = DBTerritorialWarController.getInstance():getCampScore(DBTerritorialWarController.CampType.RED) 
    self.m_redScore:setString(redCampScore)
    self.m_redOccupy:setString(tostring(redCampOccupy))
end

function DBTerritorialWarMinimapView:updateBuildCrystalSpr(isInit)
    self.m_dbCrystalCtrl = require("game.dragonBattle.DragonBattleCrystalController").getInstance()
    local data = DBTerritorialWarController.getInstance().miniMapInfo
    for _, b in pairs(data.buildingInfo) do
        local p = self.buildPointMap[b.buildingId] or nil
        local have = self.m_dbCrystalCtrl:checkBuildIsCrystalCenter(b.buildingId)
        if atoi(b.type) == WorldCityType.DB_TERRITORIAL_WAR_OLD_CASTLE then
            self:addShandongAni(b.buildingId, p, self.m_crystalBatchNode, have)
        end
    end
end

-- 添加动画
function DBTerritorialWarMinimapView:addShandongAni(buildingId, p, node, have)
    node:removeChildByTag(tonumber(buildingId))
    if not p then return end
    if not have then return end
    local config = DBTerritorialWarController.getInstance():getBuildingConfig(buildingId)
    if not config then return end
    
    local atlasfile    = "sk_shandonglight.atlas"
    local jsonfile     = "shandonglight.json"
    local buildingAnim = utils.createSpineAnimation(atlasfile, jsonfile)
    local aniStr = "animation"
    if buildingAnim then
        local len = string.len(config.skinName)
        local aniIndex = string.sub(config.skinName, len, len)
        aniStr = aniStr..aniIndex
        buildingAnim:setScale(0.5)
        buildingAnim:setTag(tonumber(buildingId))
        buildingAnim:setAnimation( 0, aniStr, true )
        buildingAnim:setPosition(ccp(p.x, p.y-25))
        node:addChild(buildingAnim)
    end
end

function DBTerritorialWarMinimapView:getBuildPos(b)
    local disPoint = ccp(0, 0)
    disPoint.x     = tonumber(b.x) - self._current_tile_count_x / 2
    disPoint.y     = tonumber(b.y) - self._current_tile_count_y / 2

    local worldPt = ccp(0, 0)
    worldPt.x     = self._current_map_width / 2 + (disPoint.x - disPoint.y) * 256 / 2 
    worldPt.y     = self._current_map_height / 2 - (disPoint.x + disPoint.y) * 140 / 2

    local p = self:getPointByWorldPoint2(worldPt)
    return p
end
 --[[********************************************************************************************
 * drawCarrLine -- 绘制 马车行军线 和 实时马车位置数据                                               *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:drawCarrLine()
    local tagNum       = 0
    if not self.carrIcons then
        self.carrIcons = {}
    end
    local carrInfo     = DBTerritorialWarController.getInstance().carrCtl:getAllStationLists()
    self.carrInfoCache = carrInfo
    self.m_carrLineBatchNode:removeAllChildren()
    for _uuid, v in pairs(self.carrIcons) do 
        if not carrInfo[_uuid] then
            self.m_carrBatchNode:removeChild(v)
            self.carrIcons[_uuid] = nil
        end
    end

    for _, v in pairs(carrInfo) do
        local stationList       = v.allStationList
        local stationBuildIds   = string.split(stationList, ";")
        local curStationBuildId = stationBuildIds[1]
        v.curStationBuildId     = curStationBuildId

        for i, sl in pairs(stationBuildIds) do 
            if sl == v.nextBuildingId then 
                v.curStationBuildId = curStationBuildId
            end
            curStationBuildId = sl
        end

        for i, sl in pairs(stationBuildIds) do 
            if stationBuildIds[i+1] == nil then break end
            local tag = tagNum
            tagNum    = tagNum+1
            local src = self.buildPointMap[sl]
            local dst = self.buildPointMap[stationBuildIds[i+1]]
            
            if src == nil or dst == nil then 
                break 
            end
            local marchLine = self.m_carrLineBatchNode:getChildByTag(tag)
            if not marchLine then 
                marchLine = CCLineBatchedSprite:call("createForLua", "foot64_ob.png", src, dst, 40, 10)
                marchLine:setColor(cc.c3b(252, 127, 2))
                marchLine:setTag(tag)
                self.m_carrLineBatchNode:addChild(marchLine)
            else
                marchLine:call("updateStartAndEnd", src, dst)
            end
        end

        -- dump(self.carrInfoCache)
        --根据马车数据，创建实时马车标识
        local iconName = "julong_icon_machexiao.png"
        if v.isBig then 
            iconName = "julong_icon_macheda.png"
        end

        local srcP = self.buildPointMap[ v.curStationBuildId ]
        local dstP = self.buildPointMap[ v.nextBuildingId    ]
        local dir  = DBTerritorialWarController.getInstance().carrCtl:getAngle(srcP.x, srcP.y, dstP.x, dstP.y)
        local scaX = 1
        local rota = 0

        if dir == 7 or dir == 1 then 
            scaX = -1
        end

        if dir == 2 then 
            rota = 90
        end

        local carrTag = atoi(v.index)
        local carrIconNode = self.m_carrBatchNode:getChildByTag(carrTag)
        if not carrIconNode then
            carrIconNode = cc.Node:create()
            local carrIconSpr = CCLoadSprite:call("createSprite", iconName)
            carrIconSpr:setTag(1)
            carrIconNode:addChild(carrIconSpr)
            carrIconNode:setTag(carrTag)
            self.carrIcons[v.uuid] = carrIconNode
            self.m_carrBatchNode:addChild( carrIconNode )
        end
        local carrIconSpr = carrIconNode:getChildByTag(1)
        if carrIconSpr then
            carrIconSpr:setScaleX(   scaX )
            carrIconSpr:setRotation( rota )
            local campColor =  DBTerritorialWarController.getInstance():getCampColor(tostring(v.campId))
            carrIconSpr:setColor(campColor)
        end
        self:updCarriageTitle(v.uuid, true)
    end

    if self.entryC ~= nil then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entryC)
        self.entryC = nil
    end
    local function update(dt) self:updateCarrIconAnim(dt) end 
    self.entryC = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
end

 --[[********************************************************************************************
 * updateCarrIconAnim -- 更新马车 标识 位置 移动                                                   *
 *                       这个函数单独走一个定时器刷新, 查 entryC 即可                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:updateCarrIconAnim()
    if self.carrInfoCache == nil then 
        return 
    end

    for _, v in pairs(self.carrInfoCache) do
        if self.carrIcons[v.uuid] == nil then
            return 
        end
        local now  = getTimeStamp()
        local curT = now - v.startTime/1000
        local totT = (v.arrivalTime - v.startTime)/1000
        local sclT = curT / totT

        if sclT > 1 then 
            sclT = 1
        end

        local srcP = self.buildPointMap[ v.curStationBuildId ]
        local dstP = self.buildPointMap[ v.nextBuildingId    ]
        local nowX = (dstP.x - srcP.x) * sclT + srcP.x
        local nowY = (dstP.y - srcP.y) * sclT + srcP.y
        self.carrIcons[v.uuid]:setPosition( ccp(nowX, nowY) )
        local campColor =  DBTerritorialWarController.getInstance():getCampColor(tostring(v.campId))
        local carrIconSpr = self.carrIcons[v.uuid]:getChildByTag(1)
        if carrIconSpr then
            carrIconSpr:setColor(campColor)
        end
    end
end

 --[[********************************************************************************************
 * updateLeftTime -- 更新倒计时                                                                  *
 *                   小地图正上方的战场倒计时                                                       *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:updateLeftTime()
    if not self.m_timeTxt then return end
    self.m_timeTxt:setString(CC_SECTOA(self.leftTime))
    self.leftTime = self.leftTime - 1
    if self.leftTime < 0 then 
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
    end
end

-- 更新建筑标题
function DBTerritorialWarMinimapView:updBuildingTitle(buildingId)
    if buildingId == nil then return end
    local config = DBTerritorialWarController.getInstance():getBuildingConfig(buildingId)
    if config == nil then
        return
	end
    local bTitleDescNode = self.m_nameBatchNode:getChildByTag(tonumber(buildingId))   
    local showObtain = config.obtain == "1"
    local state =  not showObtain and self.showBTitleType ~= DBTerritorialWarMinimapView.BuildTitleType.NAME
    if bTitleDescNode then
        bTitleDescNode:setVisible(not state)
    end
    if state then return end

    local str = ""
    if self.showBTitleType == DBTerritorialWarMinimapView.BuildTitleType.NAME then
        str = string.join("",   "<s 16><c E6B34Fff>", getLang( self:getBuildingName(buildingId) ))
    elseif self.showBTitleType == DBTerritorialWarMinimapView.BuildTitleType.BUILD_SCORE_GET then
        local scorePer = config.point or 0
        str = string.join("",   "<s 16><c E6B34Fff>", getLang( "5200310", scorePer))
    elseif self.showBTitleType == DBTerritorialWarMinimapView.BuildTitleType.BUILD_SCORE_VS then
        local buildData = DBTerritorialWarController.getInstance():getBuildDataById(buildingId)
        local num1,num2 = 0,0
        if buildData then
            num1 = buildData.team0
            num2 = buildData.team1
        end
        str = string.join("", "<s 16><c ff0000ff>",num1, "<c ffffffff> vs <c 00E6FFff>", num2)
    end

    if not bTitleDescNode then
        local spr = cc.Node:create()
        local bg  = CCLoadSprite:createSprite("buildingtitle_bg.png")
        bg:setAnchorPoint(cc.p(0.5, 0.5))
        bg:setScaleX(0.5)
        spr:addChild(bg)
    
        spr:setAnchorPoint(cc.p(0.5, 0.5))
        local text = IFHyperlinkText:call("create", str, cc.size(200,0), true, false)
        text:setAnchorPoint(cc.p(0.5, 0.5))
        text:setTag(1001)
        spr:addChild(text)
    
        local p = self.buildPointMap[buildingId]
        spr:setPositionX(p.x)
        spr:setPositionY(p.y + 60)
        spr:setTag(tonumber(buildingId))

        self.m_nameBatchNode:addChild( spr )
    else
        local textNode = bTitleDescNode:getChildByTag(1001)
        if textNode then
            textNode:removeFromParent()
            local text = IFHyperlinkText:call("create", str, cc.size(200,0), true, false)
            text:setAnchorPoint(cc.p(0.5, 0.5))
            text:setTag(1001)
            bTitleDescNode:addChild(text)
        end
    end  
end

-- 更新马车标题
function DBTerritorialWarMinimapView:updCarriageTitle(_uuid, isDraw)
    local marchInfo = DBTerritorialWarController.getInstance().carrCtl:getMarchInfo(_uuid)
    if not marchInfo then return end
    local carrIconNode = self.carrIcons[marchInfo.uuid]
    if not carrIconNode then return end
    local cityIndex = marchInfo.m_data.index
    local tagNum = atoi(cityIndex)

    local bTitleDescNode = carrIconNode:getChildByTag(tagNum)   
    local showObtain = true
    local state =  not showObtain and self.showBTitleType ~= DBTerritorialWarMinimapView.BuildTitleType.NAME
    if bTitleDescNode then
        bTitleDescNode:setVisible(not state)
    end
    if state then return end
    local isBig = marchInfo.m_data.isBig
    local str = ""
    if self.showBTitleType == DBTerritorialWarMinimapView.BuildTitleType.NAME then
        local name = getLang( DBTerritorialWarController:getInstance():getCarriageNameAndDesc(isBig) )
        str = string.join("",   "<s 16><c E6B34Fff>", name )
    elseif self.showBTitleType == DBTerritorialWarMinimapView.BuildTitleType.BUILD_SCORE_GET then
        local scorePer = DBTerritorialWarController:getInstance().carrCtl:getCarriageScorePer(isBig)
        str = string.join("",   "<s 16><c E6B34Fff>", getLang( "5200310", scorePer))
    elseif self.showBTitleType == DBTerritorialWarMinimapView.BuildTitleType.BUILD_SCORE_VS then
        local occupyAddCrystalValue = marchInfo.m_data.occupyAddCrystalValue
        local temp = {}
        for _, v in pairs(occupyAddCrystalValue or {}) do
            local num = atoi(v.crystalValue)
            temp[v.campId] = num
        end
        local num1 = temp["1"] or 0
        local num2 = temp["0"] or 0
        str = string.join("", "<s 16><c 00E6FFff>",num1, "<c ffffffff> vs <c ff0000ff>", num2)
    end
    if not bTitleDescNode then
        local spr = cc.Node:create()
        local bg  = CCLoadSprite:createSprite("buildingtitle_bg.png")
        bg:setAnchorPoint(cc.p(0.5, 0.5))
        bg:setScaleX(0.5)
        spr:addChild(bg)
    
        spr:setAnchorPoint(cc.p(0.5, 0.5))
        local text = IFHyperlinkText:call("create", str, cc.size(200,0), true, false)
        text:setAnchorPoint(cc.p(0.5, 0.5))
        text:setTag(1001)
        spr:addChild(text)
        spr:setTag(tagNum)
        spr:setPositionY(25)
        spr:setScale(0.8)
        bTitleDescNode = spr
        carrIconNode:addChild( spr )
    else
        local textNode = bTitleDescNode:getChildByTag(1001)
        if textNode then
            textNode:removeFromParent()
            local text = IFHyperlinkText:call("create", str, cc.size(200,0), true, false)
            text:setAnchorPoint(cc.p(0.5, 0.5))
            text:setTag(1001)
            bTitleDescNode:addChild(text)
        end
    end
    if isDraw and bTitleDescNode then
        self:addBuildingExtNode(bTitleDescNode, atoi(cityIndex), nil, marchInfo.uuid)
    end 
end

 --[[********************************************************************************************
 * initMap -- 初始化地图                                                                         *
 *            地图的缩略图是由4张图拼接而成                                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:initMap()
    local arrAnchor = {ccp(1, 0), ccp(0, 0), ccp(1, 1), ccp(0, 1)}
    for i = 1, 4 do
        local picStr = string.format( "twminimap_%d.png", i)
        local spr    = CCLoadSprite:createSprite(picStr)
        spr:setAnchorPoint(arrAnchor[i])
        spr:setPosition(self.viewCenterPoint)
        self.m_mapBatchNode:addChild(spr)
    end
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:onExit()
    unregisterScriptObserver(self, "MSG_DBTERRITORIALWAR_UPDATE_CARR_DATA_FOR_MINIMAP")
	unregisterScriptObserver(self, "DBTerritorialWarInfoWithRouteChange")
    unregisterScriptObserver(self, "updateDBTerritorialWarMiniMapData")
    unregisterScriptObserver(self, "DBTerritorialWarMiniMapGuideAni")
    unregisterScriptObserver(self, "DBTerritorialWarMiniMapGuideMovemap")
    unregisterScriptObserver(self, "DBTW_REFRESH_BUILD")
    unregisterScriptObserver(self, "DBTW_REFRESH_MINIMAPBAR")
    unregisterScriptObserver(self, "DB_REFRESH_CRYSTAL")
    
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    if self.entryC ~= nil then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entryC)
        self.entryC = nil
    end
	CCSafeNotificationCenter:postNotification("MSG_DBBATTLE_LOG_VIEW_RESUME")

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

 --[[********************************************************************************************
 * addDBStatusBtn -- 添加侧边按钮                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:addDBStatusBtn()
    -- 战斗记录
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

    -- 指挥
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

    -- 建筑标题显示切换
    self.showBTitleType = DBTerritorialWarMinimapView.BuildTitleType.NAME
    self.preBTitleType = self.showBTitleType
    local bTitleNode = cc.Node:create()
    self:addChild(bTitleNode)
    bTitleNode:setPosition(self.winSize.width - 50, self.winSize.height - 500)
    self.m_dbChangeBTitleBtn = CCLoadSprite:call("createSprite", "flag_box.png")--new_iconBg --flag_box
    -- self.m_dbChangeBTitleBtn:setScale(0.8)
    -- local icon = CCLoadSprite:call("createSprite", "dragonDataBtn.png")
    -- icon:setPosition(0, 10)
    -- icon:setScale(0.8)
    
    local label = cc.Label:createWithSystemFont(getLang("5200313"), "Helvetica", 18, cc.size(66,0))-- 默认显示建筑名
    label:setColor(cc.c3b(244, 204, 119))
    -- label:setAnchorPoint(ccp(0.5, 0.5))
    label:setPosition(5, 0)
    self.m_dbChangeBTitleLabel = label
    
    bTitleNode:addChild(self.m_dbChangeBTitleBtn)
    bTitleNode:addChild(icon)
    bTitleNode:addChild(label)

    -- if CCCommonUtilsForLua:isFunOpenByKey("db_buildingTitle_on") then
    --     self.m_dbChangeBTitleBtn:setVisible(true)
    --     bTitleNode:setVisible(true)
    -- else
    --     self.m_dbChangeBTitleBtn:setVisible(false)
    --     bTitleNode:setVisible(false)
    -- end
end

 --[[********************************************************************************************
 * addStatusBtn -- 添加顶部信息状态栏                                                              *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:addStatusBtn()
    self.bottomSpr = CCLoadSprite:createSprite("bg_02.png")
    self.bottomSpr:setAnchorPoint(ccp(0,0))
    self.bottomSpr:setPosition(ccp(0,0))
    self:addChild(self.bottomSpr)

    local  proxy  = cc.CCBProxy:create()
    local ccbiURL = "ccbi/DBTerritorialWarMinimapBar.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        print("DBTerritorialWarMinimapBar loadccb error")
        return false
    end
    self:addChild(nodeccb)
    nodeccb.owner = self

    self.m_timeTxt:setString("00:00:00")
    self.m_blueName:setString("0")
    self.m_blueRally:setString("0")
    self.m_blueOccupy:setString("0")
    self.m_blueNum:setString("0")

    self.m_redName:setString("0")
    self.m_redRally:setString("0")
    self.m_redOccupy:setString("0")
    self.m_redNum:setString("0")
end

 --[[********************************************************************************************
 * addBackBtn -- 添加返回按钮                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:addBackBtn()
    self.m_returnBtn = CCLoadSprite:createSprite("icon_01.png")
    self:addChild(self.m_returnBtn)

    local btnSize = self.m_returnBtn:getContentSize()
    self.m_returnBtn:setPosition(btnSize.width / 2, 50)
end

 --[[********************************************************************************************
 * onTouchBegan --                                                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    return true
end

 --[[********************************************************************************************
 * onTouchMoved -- 不做任何操作                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:onTouchMoved(x, y)

end

 --[[********************************************************************************************
 * onTouchEnded -- 点击结束                                                                      *
 *                 这里要做多个判断                                                               *
 *                 如果点到 返回按钮，则调用 closeSelf，关闭界面                                     *
 *                 如果点击到地图,则做坐标转换，跳转到大地图                                          *
 *                 如果点击到地图上的建筑，则直接搜索大地图中的建筑位置，并跳转                          *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    if isTouchInsideVis(self.m_returnBtn, x, y) then
        self:closeSelf() -- 左下角 关闭小地图 按钮  
        return
    end
    if isTouchInsideVis(self.m_dbRecordBtn, x, y) then
        self:doClickDBRecordBtn()
        return
    elseif isTouchInsideVis(self.m_dbDataBtn, x, y) then
        self:doClickDBDataBtn()
        return
    elseif isTouchInsideVis(self.m_dbChangeBTitleBtn, x, y) then
        self:doClickDBBTitleBtn()
        return
    end

    local nodeSpace = self.m_container:convertToNodeSpace(ccp(x, y))
    local pt        = self:getWorldPointByPoint(nodeSpace)

    --小地图和大地图不是等比例缩放，大地图周边有空白海域，东北、西南、西北方向50行，东南49行
    --256*50 = 12800 128*50 = 6400
    -- pt = ccp( 50 + pt.x, 50 + pt.y)

    local bChildren = self.m_buildBatchNode:getChildren()
    for i = 1, #bChildren do
        if isTouchInsideVis(bChildren[i], x, y) then
            pt = bChildren[i].mapPoint
            break
        end
    end

    if WorldController:call("isInMap", pt.x, pt.y) then
        local instance = WorldMapView:call("instance")
        if instance then
            instance:call("removeCover")
            instance:call("gotoTilePoint", pt, self.currentServerId)

            local function callback() self:moveBack() end
            local func = cc.CallFunc:create(callback)
            local dst  = ccp( -nodeSpace.x + self.winSize.width  / 2
                            , -nodeSpace.y + self.winSize.height / 2
                        )
            self.m_viewPort:call("scrollTo", dst, func, true)
        end
    end
end

 --[[********************************************************************************************
 * getWorldPointByPoint -- 根据 小地图上的点位置，转换为大地图点位置                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:getWorldPointByPoint(pt)
    local rp        = self:getRealPosByPoint(self.viewCenterPoint)
    local miniPtSub = ccp(pt.x - rp.x, pt.y - rp.y)
    local scale     = MINIMAP_SCALE
    
    miniPtSub.x = miniPtSub.x * self._current_map_width / 1920 * scale
    miniPtSub.y = miniPtSub.y * self._current_map_width / 1920 * scale
    
    miniPtSub.x = miniPtSub.x + self._current_map_width / 2
    miniPtSub.y = miniPtSub.y + self._current_map_height / 2

    local fp = self:getTileMapPointByViewPoint(miniPtSub)
    return fp
end

 --[[********************************************************************************************
 * getPointByWorldPoint2 -- 根据 大地图上的位置，转换为小地图坐标                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:getPointByWorldPoint2(pt)
    local rp        = ccp(0, 0)
    rp.x            = pt.x - self._current_map_width / 2
    rp.y            = pt.y - self._current_map_height / 2
    
    local miniPtSub = ccp(0, 0)
    local scale     = MINIMAP_SCALE
    
    miniPtSub.x     = rp.x * 1920 * scale / self._current_map_width 
    miniPtSub.y     = rp.y * 1136 * scale / self._current_map_height  
        
    local minPt     = ccp(0, 0)
    local rpp       = self:getRealPosByPoint(self.viewCenterPoint)
    minPt.x         = miniPtSub.x + rpp.x
    minPt.y         = miniPtSub.y + rpp.y

    return minPt
end

 --[[********************************************************************************************
 * getRealPosByPoint -- 获取真实坐标                                                              *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:getRealPosByPoint(pt)
    local disPoint = ccp(0, 0)
    disPoint.x     = pt.x - self.viewCenterPoint.x
    disPoint.y     = pt.y - self.viewCenterPoint.y

    local rp       = ccp(0, 0)
    rp.x           = self.viewCenterPoint.x + (disPoint.x - disPoint.y) * _tile_width / 2
    rp.y           = self.viewCenterPoint.y + (disPoint.x + disPoint.y) * _tile_height / 2
    return rp
end

 --[[********************************************************************************************
 * getTileMapPointByViewPoint --                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:getTileMapPointByViewPoint(viewPoint)
    local disPoint = ccp(0, 0)
    disPoint.x     = viewPoint.x - self._current_map_width / 2
    disPoint.y     = viewPoint.y - self._current_map_height / 2
    local x        = disPoint.x / _tile_width * 2
    local y        = disPoint.y / _tile_height * 2
    local a        = x - y
    local b        = -x - y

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

 --[[********************************************************************************************
 * moveBack -- 当在小地图上 点击了某一个位置，对地图播放一个放大动画，然后关闭窗口，跳转到大地图对应位置      *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:moveBack()
    local function close() self:closeSelf() end

    local s       = 6.0
    local time    = 0.4

    local x, y    = self.m_container:getPosition()
    local pt      = ccp(x - self.winSize.width / 2, y - self.winSize.height / 2)
    pt.x          = pt.x * s + self.winSize.width / 2
    pt.y          = pt.y * s + self.winSize.height / 2
    
    local moveTo  = cc.MoveTo:create(time, pt)
    local scaleTo = cc.ScaleTo:create(time, s)
    local spawn   = cc.Spawn:create(moveTo, scaleTo)
    local func    = cc.CallFunc:create(close)
    local seq     = cc.Sequence:create(spawn, func)

    self.m_container:stopAllActions()
    self.m_container:runAction(seq)
end

-- 战斗记录
function DBTerritorialWarMinimapView:doClickDBRecordBtn(params)
	local view = Drequire("game.dragonBattle.DragonBattleRecordView"):create(params)
    if view then
        view:setInOtherView()
        self:addChild(view)
    end
end

-- 指挥
function DBTerritorialWarMinimapView:doClickDBDataBtn()
    local view = Drequire("game.dragonBattle.S10.command.DragonBattleCommandDataView"):create()
    PopupViewController:addPopupView(view)
end

-- 显示建筑标题切换
function DBTerritorialWarMinimapView:doClickDBBTitleBtn()
    local btnStr = ""
    if self.preBTitleType ~= self.showBTitleType then
        self.preBTitleType = self.showBTitleType
    end

    if self.preBTitleType == DBTerritorialWarMinimapView.BuildTitleType.NAME then
        btnStr = getLang("5200312")
        self.showBTitleType = DBTerritorialWarMinimapView.BuildTitleType.BUILD_SCORE_GET
    end
    if self.preBTitleType == DBTerritorialWarMinimapView.BuildTitleType.BUILD_SCORE_GET then
        btnStr = getLang("5200311")
        self.showBTitleType = DBTerritorialWarMinimapView.BuildTitleType.BUILD_SCORE_VS
    end
    if self.preBTitleType == DBTerritorialWarMinimapView.BuildTitleType.BUILD_SCORE_VS then
        btnStr = getLang("5200313")
        self.showBTitleType = DBTerritorialWarMinimapView.BuildTitleType.NAME
    end
    
    self.m_dbChangeBTitleLabel:setString(btnStr)
    for buildId, v in pairs(self.buildPointMap) do
        self:updBuildingTitle(buildId)
    end

    local carrInfo     = DBTerritorialWarController.getInstance().carrCtl:getAllStationLists()
    for _, v in pairs(carrInfo) do
        self:updCarriageTitle(v.uuid)
    end
end

-- 关闭
function DBTerritorialWarMinimapView:closeSelf()
    DBTerritorialWarController.getInstance():setMiniMapShowState(false)
	PopupViewController:call("removePopupView", self)
end

 --[[********************************************************************************************
 * getPlayerSpr -- 获取玩家标记 图片                                                              *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:getPlayerSpr(uid, isLeader)
    local picName    = "position_alli.png"
    local scaleValue = 1
    if isLeader == "1" then 
        picName = "position_lord.png"
        scaleValue = 0.4
    end
    if uid == PlayerInfoController:getUid() then 
        picName = "position_city.png"
        scaleValue = 0.4
    end
    local spr = CCLoadSprite:createSprite(picName)
    spr:setAnchorPoint(0.5, 0)
    spr:setScale(scaleValue)
    return spr
end

--[[********************************************************************************************
* getBuildingPic -- 获取建筑的图标皮肤名                                                          *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarMinimapView:getBuildingPic(buildId)
   local config = DBTerritorialWarController.getInstance():getBuildingConfig( buildId )
   if config == nil then
       return nil
   end
   return config.miniSkinName..".png"
end

 --[[********************************************************************************************
 * getBuildingName -- 获取建筑 名称                                                              *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarMinimapView:getBuildingName(buildId)
    local config = DBTerritorialWarController.getInstance():getBuildingConfig( buildId )
	if config == nil then
		return ""
	end
    return config.name
end

function DBTerritorialWarMinimapView:onClickIntro()
    local view = Drequire("game.dragonBattle.DragonBattleOBIntroView"):create()
    if view then PopupViewController:addPopupView(view) end
end

function DBTerritorialWarMinimapView:addBuildingExtNode(nodeInfo,cityIndex,buildingId, carriageUuid) 
    local pos = ccp(0,0)
    local node = cc.Node:create()
    nodeInfo:addChild(node)
    local param = {
		parent = node,
		posX = pos.x,
		posY = pos.y,
		cityIndex = cityIndex,
		showType = 2,
		posXOffset = -60,
		posYOffset = 0,
	}
    if not string.isNilOrEmpty(carriageUuid) then
        param.carriageUuid = carriageUuid
    end
	Drequire("game.dragonBattle.S10.command.DragonCommandMapMarkNode"):create(param)
end

return DBTerritorialWarMinimapView