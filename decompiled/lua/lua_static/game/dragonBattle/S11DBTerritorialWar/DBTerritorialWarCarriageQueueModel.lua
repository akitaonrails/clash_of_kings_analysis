-- 马车
local DBTerritorialWarCarriageQueueModel = class("DBTerritorialWarCarriageQueueModel", Drequire("game.commercialDarts.model.BaseQueueModel"))
local DBTerritorialWarCarriageController = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarCarriageController")

local DBTWCMarchAction = 
{
   NONE = 0,
   WALK = 1,
   STOP = 2,
   OVER = 3,
   BUILD = 4, -- 建筑状态
}

function DBTerritorialWarCarriageQueueModel:parse(data,isInit)
    local isCleanMarchLine = false
    --地图用
    if self.marchTag == 0 then
        self.marchTag = WorldController:call("getMarchTag")
    end
    --队列用
    if self.marchQid == 0 then
        self.marchQid = QueueController:call("getQID", QueueType.TYPE_MARCH) + self.marchTag
    end
    self.uuid = data.uuid
    local status = tonumber(data.status) --0 初始 1 行进 2 到站停留 3 到终点站
    local startTime = atoi(data.startTime)
    local arrivalTime = atoi(data.arrivalTime)
    local carr           = {}
    carr.uuid            = data.uuid
    carr.goodsNum        = tonumber(data.goodsNum)
    carr.isBig           = data.isBig == "1"
    carr.startTime       = startTime
    carr.arrivalTime     = arrivalTime
    carr.pointId         = tonumber(data.pointId)
    carr.nextPoint       = tonumber(data.nextPoint)
    carr.status          = status
    carr.nextBuildingId  = data.nextBuildingId
    carr.allStationList  = data.allStationList
    carr.index           = data.index
    carr.realIndex       = data.realIndex
    carr.carriageIndex   = data.carriageIndex
    carr.campId          = data.campId
    carr.allianceId      = data.allianceId or ""
    carr.occupyAddCrystalValue = data.occupyAddCrystalValue

    self.m_data = carr
    self.m_dir = -1
    self.startTime = startTime
    self.endTime = arrivalTime
    self.m_campId = data.campId
    local srcPoint = WorldController:call("getPointByIndex", self.m_data.pointId)
    local src = WorldController:call("getViewPointByTilePoint", srcPoint)
    src.y = src.y + 192 --128*1.5
    local endPoint = WorldController:call("getPointByIndex", self.m_data.nextPoint)
    local dst = WorldController:call("getViewPointByTilePoint", endPoint)
    dst.y = dst.y + 192 --128*1.5
    self.startPointMap = src
    self.endPointMap = dst
    if srcPoint then
        if atoi(srcPoint.x) ~= self.startPoint.x or  atoi(srcPoint.y) ~= self.startPoint.y then 
            isCleanMarchLine = true 
        end
        self.startPoint.x = atoi(srcPoint.x)
        self.startPoint.y = atoi(srcPoint.y)
    end
    if endPoint then
        if atoi(endPoint.x) ~= self.endPoint.x or  atoi(endPoint.y) ~= self.endPoint.y then 
            isCleanMarchLine = true 
        end
        self.endPoint.x = atoi(endPoint.x)
        self.endPoint.y = atoi(endPoint.y)
    end
    self.leagueAsn = data.asn or ""
    self.playerName = data.o or ""
    local scaleValue = CCCommonUtilsForLua:getPropByIdGroup("data_config","territorialWar","k5")
    self.m_scaleValue = tonumber(scaleValue)
    
    if status == DBTWCMarchAction.NONE or status == DBTWCMarchAction.OVER then
        isCleanMarchLine = true
    end
    if isCleanMarchLine then  --如果其实点发生变化，删除掉行军线
        self:clearMarch()
    end
    
    return self.m_data
end

function DBTerritorialWarCarriageQueueModel:getCarriageBgParam()
    local size = cc.size(150,270)
    local sizeW = size.width
    local sizeH = size.height
    local dir = self.m_dir
    local carriageSize = {
        cc.size(320,200),cc.size(120,240),cc.size(320,200),cc.size(380,160),
        cc.size(270,270),cc.size(160,300),cc.size(295,280),
    }
    local tSize = {
        cc.size(150,300),cc.size(150,270),cc.size(150,270),cc.size(150,270),
        cc.size(150,330),cc.size(150,270),cc.size(150,330),
    }
    size = tSize[dir]
    local _csize = carriageSize[dir]
    local _pos = {
       cc.p(-_csize.width*0.5,-_csize.height*0.5),cc.p(0,-_csize.height*0.5),
       cc.p(_csize.width*0.5,-_csize.height*0.5),cc.p(-_csize.width*0.5,-_csize.height*0.5),
       cc.p(_csize.width*0.5,_csize.height*0.5), cc.p(-_csize.width*0.5,-_csize.height*0.5),
       cc.p(-_csize.width*0.5,_csize.height*0.5),
    }
    local rotaArr = {60, 0, -60, 0, 45, 0, -60}
    local rota = rotaArr[dir]
    local pos = _pos[dir]
    return size,pos,rota
end

function DBTerritorialWarCarriageQueueModel:setRealIndex(index)
    self.m_data.realIndex = index
end

function DBTerritorialWarCarriageQueueModel:setOwnerType(mineUid, campId)
    if self.ownerInfo.uid == mineUid then
        self.ownerType = PlayerType.PlayerSelf
        self:notifyCDView()
    --抢了别人的镖车 嘿嘿
    elseif campId ~= -1 and  tonumber(self.m_campId)  == tonumber(campId)  then
        self.ownerType = PlayerType.PlayerAlliance
    else
        local beforeOwnerType = self.ownerType
        self.ownerType = PlayerType.PlayerOther
        if beforeOwnerType == PlayerType.PlayerSelf then return self.marchQid end
    end
end

local namePosArr = {
    ccp(0,-100),ccp(0,-140),ccp(0,-100),ccp(0,-100),
    ccp(0,-100),ccp(0,-100),ccp(0,-100),
}
function DBTerritorialWarCarriageQueueModel:createMarchNode(dir,isNewCreated, carrPos, angle)
    self.m_dir = dir
    self.m_angle = angle

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json     = rootPath .. "twmache.json"
    local atlas    = rootPath .. "sk_twmache.atlas"
    
    local isBig = self.m_data.isBig
    if isBig then 
        json  = rootPath .. "twbigmache.json"
        atlas = rootPath .. "sk_twbigmache.atlas"
    end
    local aniName   = string.format("walk_%d", dir)
    local marchNode = IFAvatarMarchSkNode:call("createWithJsonAndAtlas", json, atlas, aniName, "", "", "")
    if marchNode then
        marchNode:setScale(self.m_scaleValue)
        marchNode:setTag(self.marchTag)
        WorldMapView:call("addAvatarMarchNodeToBatch", marchNode)

        local size,pos,rota= self:getCarriageBgParam()
        local touchspr = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
        touchspr:setContentSize(size)
        -- touchspr:setPosition(pos)
        touchspr:setRotation(rota)
        touchspr:setOpacity(0)
        touchspr:setTag(101)
        marchNode:addChild(touchspr)
    end

    local nameNode = cc.Node:create()
    nameNode:setScale(1/self.m_scaleValue)
    nameNode:setTag(102)
    marchNode:addChild(nameNode)
    -- 晶矿
    local cystalNode = cc.Node:create()
    cystalNode:setScale(1/self.m_scaleValue)
    cystalNode:setTag(103)
    marchNode:addChild(cystalNode)
    -- 名称背景
    local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
    nameBg:setPositionY(20)
    nameNode:addChild(nameBg)

    -- 名称
    local name = getLang( DBTerritorialWarController:getInstance():getCarriageNameAndDesc(isBig) )
    if dir then
        nameNode:setPosition(namePosArr[dir])
        name = name .. "#" .. dir
    end
    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    nameLabel:setString(    name )
    nameLabel:setColor(     cc.c3b(255,255,255)  )
    nameLabel:setPositionY( 20                   )
    nameNode:addChild(          nameLabel            )

    self:createTestButton(self.uuid, nameNode)--uid按钮测试用

	-- 阵营图标
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    self:updateNode()
    self:addCommandMarkNew(marchNode, atoi(self.m_data.index))

    --如果是新马车，则播放出生特效
    if isNewCreated and marchNode then 
        local csJson  = "machuansong.json"
        local csAtlas = "sk_machuansong.atlas"
        local _animationObj = utils.createSpineAnimation(csAtlas, csJson)
        if _animationObj then
            marchNode:addChild( _animationObj )
            _animationObj:setAnimation(0, "animation", false)
            local animtime = _animationObj:call("getAnimationDuration", "animation")
            _animationObj:runAction(utils.getDelayAction(animtime, function (  )
                _animationObj:removeFromParent()
            end))
        end
    end

    return marchNode
end

function DBTerritorialWarCarriageQueueModel:updateCrystalRemainNum()
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS13Buff_face")

    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if type(marchNode) == "number" or not marchNode then return end
    local cystalNode = marchNode:getChildByTag(103)
    if not cystalNode then return end
    local goodsNum = self.m_data.goodsNum
    local goodsNumLabel = cystalNode:getChildByTag(1002)
    if not goodsNumLabel then
        local crystalBg = CCLoadSprite:call("createSprite", "name_bg.png")
        cystalNode:addChild(crystalBg)
        goodsNumLabel = cc.Label:createWithSystemFont(goodsNum, "Helvetica", 20, cc.size(0.0,0))
        goodsNumLabel:setTag(1002)
        cystalNode:addChild(goodsNumLabel)
        local cystalSpr = CCLoadSprite:call("createSprite", "db_icon_jingkuang.png")
        cystalSpr:setScale(0.6)
        cystalSpr:setPositionX(-90)
        local pos = namePosArr[self.m_dir]
        if pos then
            cystalNode:setPosition(cc.p(pos.x, pos.y+25))
        end
        cystalNode:addChild(cystalSpr)
    end
    if goodsNumLabel then
        goodsNumLabel:setString(goodsNum)
    end
end

function DBTerritorialWarCarriageQueueModel:updateNode()
    self:updateCamp()
    self:updateCrystalRemainNum()
end

function DBTerritorialWarCarriageQueueModel:updateCamp()
    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if type(marchNode) == "number" or not marchNode then return end
    local nameNode = marchNode:getChildByTag(102)
    if not nameNode then return end
    local cIcon = ""
    if self.m_campId == DBTerritorialWarController.CampType.RED then 
        cIcon = "redteamIcon.png"
    end
    if self.m_campId == DBTerritorialWarController.CampType.BLUE then 
        cIcon = "blueteamIcon.png"
    end
    local showCamp = not string.isNilOrEmpty(cIcon)
    local spr = nameNode:getChildByTag(3)
    if not spr then
        spr = CCLoadSprite:call("createSprite", cIcon)
        spr:setPositionX(   -100           )
        spr:setPositionY(   20             )
        spr:setAnchorPoint( cc.p(0.5, 0.5) )
        spr:setTag(3)
        nameNode:addChild(      spr            )
    end
    spr:setVisible(showCamp)
    local frame = CCLoadSprite:call("getSF", cIcon)
    spr:setSpriteFrame(frame)
end

-- 马车uid测试按钮
function DBTerritorialWarCarriageQueueModel:createTestButton(title, parentNode)
    --测试环境下展示马车id
    if CCCommonUtilsForLua:isFunOpenByKey("carriage_info_testshow") then
        local btn = cc.ControlButton:create(title, "Helvetica", 18)
        btn:setPosition(ccp(0, -15))
        CCCommonUtilsForLua:call("setButtonSprite", btn, "BTN_huanganniu.png")

        local function onSure( ... )
            CCDeviceForLua:call("clipboardSetText", title)
        end
        btn:addHandleOfControlEvent(onSure, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        parentNode:addChild(btn)
    end
end

function DBTerritorialWarCarriageQueueModel:updateMarch(marchNode, dir, angle)
    if dir == self.m_dir then return end
    self.m_dir = dir
    self.m_angle = angle
    local animationObj    = marchNode:call("getAnimationObj")
    local aniName         = string.format("walk_%d", dir)
    animationObj:setAnimation(0, aniName, true)
end

function DBTerritorialWarCarriageQueueModel:addCommandMarkNew(spr, cityIndex)
    local pos = ccp(0,0)
	local posXOffset = -20
	local posYOffset = spr:getContentSize().height + 20
    if self.m_dir == 2 then
        posYOffset = posYOffset + 180
    end
    local param = {
		parent = spr,
		posX = pos.x,
		posY = pos.y,
		cityIndex = cityIndex,
		posXOffset = posXOffset,
		posYOffset = posYOffset,
		showType = 1,
        carriageUuid = self.uuid,
        scaleNum = 1/self.m_scaleValue,
	}
	Drequire("game.dragonBattle.S10.command.DragonCommandMapMarkNode"):create(param)
end

function DBTerritorialWarCarriageQueueModel:getLocation()
    local pos = self.endPointMap
    if not self.posX then
        self:updateModelPos(0)
    end
    if self.posX and self.posY then
        pos = cc.p(self.posX, self.posY)
    end
    return pos
end

function DBTerritorialWarCarriageQueueModel:update(now, dt, followMarchId)
    local src = self.startPointMap
    local dst = self.endPointMap
    local startTime = self.m_data.startTime/1000
    local arrivalTime = self.m_data.arrivalTime/1000
    local carrPos = self:updateModelPos(dt)

    local dir,angle      = DBTerritorialWarCarriageController.getInstance():getAngle(src.x, src.y, dst.x, dst.y)
    local moveTime = arrivalTime - startTime
    local srcPos   = src
    local dstPos   = dst

    --判断马车是否刚创建的
    local allStationList = self.m_data.allStationList
    local isNewCreated = false
    local stationIds   = string.split(allStationList, ";")
    local timeDiff     = math.abs( getTimeStamp() - startTime )
    if stationIds[2] == self.m_data.nextBuildingId and timeDiff < 3 then 
        isNewCreated  = true
    end

    local addFlag = false
    self:refreshMarchLine(src, dst, self.marchTag)

    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if not marchNode then
        marchNode = self:createMarchNode(dir, isNewCreated, carrPos, angle)
        addFlag = true
    else
        self:updateMarch(marchNode, dir, angle)
    end
    if self.posX and self.posY then
        marchNode:setPosition(self.posX, self.posY)
    end
    
    if self.uuid == followMarchId then self:jumpToTarget(marchNode) end
    
    return addFlag
end

function DBTerritorialWarCarriageQueueModel:updateModelPos(dt)
    local src = self.startPointMap
    local dst = self.endPointMap

    local startTime = self.m_data.startTime/1000
    local arrivalTime = self.m_data.arrivalTime/1000
    local carrPos = dst
    if self.m_data.status == DBTWCMarchAction.WALK or self.m_data.status == DBTWCMarchAction.STOP then --行进/停留
        if self.curDt == nil then 
            local now = getTimeStamp()
            self.curDt = now - startTime
            self.totDt = arrivalTime - startTime
            if self.curDt > self.totDt then 
                self.curDt = self.totDt
            end
        end
        if self.curDt > self.totDt then 
            self.curDt = self.totDt
        end
        local s  = self.curDt / self.totDt
        self.curDt  = self.curDt + dt
        local nx = (dst.x - src.x)*s + src.x
        local ny = (dst.y - src.y)*s + src.y
        carrPos  = cc.p(nx, ny)
        self.posX = nx
        self.posY = ny
    end
    return carrPos
end

--[[********************************************************************************************
* refreshMarchLine -- 刷新马车的行军线                                                           *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarCarriageQueueModel:refreshMarchLine(src, dst, tag)
    local marchLine = WorldMapView:call("getMarchLineByTag", tag)
    if not marchLine then 
        marchLine = CCLineBatchedSprite:call("createForLua", "foot64.png", src, dst, 40, 10)
        if self:isDarts() then
            marchLine:setColor(cc.c3b(255, 127, 0))
        end 
        marchLine:setTag(tag)
        WorldMapView:call("addMarchLine", marchLine)
    else
        marchLine:call("updateStartAndEnd", src, dst)
    end
    return marchLine
end

function DBTerritorialWarCarriageQueueModel:checkOverTime(dt)
    local now = WorldController:call("getTime")
    local endTime = self.endTime
    if self.obtainInfo then
        endTime = self.obtainEndTime
    end
    if endTime < now then
        self:clearMarch()
        if self.ownerType == PlayerType.PlayerSelf then
            if self:isBack() then
                CCCommonUtilsForLua:call("flyHint", "march_icon.png", getLang("136002"), getLang("136003", self.ownerInfo.name), 2, 0, true)
            end
            return self.uuid, self.marchQid
        end

        return self.uuid
    end
end

function DBTerritorialWarCarriageQueueModel:clearMarch()
    local world = WorldMapView:call("instance")
    if not world then return end
    -- 删除马车的行军线 
    local drawRoadNode = world:call("getDrawRoadNode")
    if drawRoadNode then
        drawRoadNode:removeChildByTag(self.marchTag)
    end

    local marchNode = world:call("getMapMarchNode")
    if marchNode then
        marchNode:removeChildByTag(self.marchTag)
    end
    world:call("eraseAvatarMarchNode", self.marchTag)
end

function DBTerritorialWarCarriageQueueModel:isClickOnSelf(pt)
    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if marchNode and marchNode:getParent() then
        local touchBg = marchNode:getChildByTag(101)
        if isTouchInside(touchBg, pt.x, pt.y) then
            return true
        end
    end
end

function DBTerritorialWarCarriageQueueModel:isBack()
    return self.stateType == MarchStateType.StateReturn
end

function DBTerritorialWarCarriageQueueModel:isOccupy()
    return self.stateType == MarchStateType.StateOccupy
end

function DBTerritorialWarCarriageQueueModel:getRallyState()
    local state = -1 -- 1返回 2集结 3驻守 4行军 
    if self.marchType == MarchMethodType.MethodRally or self.marchType == MarchMethodType.MethodUnion then
        local now = WorldController:call("getTime")
        state = 4
        if self.marchType == MarchMethodType.MethodRally then
            if self.stateType == MarchStateType.StateOccupy then
                state = 3
                if self.allianceTeamCreateTime>0 and now < self.startTime then
                    state = 2
                end
            end
            if self.stateType == MarchStateType.StateReturn then
                state = 1
            end
        end
    end
    return state
end

return DBTerritorialWarCarriageQueueModel