--boss(伊欧德)
local AngleConst = 180 / math.pi
--动画方向误差角度
local AniAngle = 22.5
local winSize = cc.Director:getInstance():getWinSize()
local halfWinSize = cc.size(winSize.width / 2, winSize.height / 2)
local BossAttackBossMarch = class("BossAttackBossMarch")
local BossAttackCtl = require("game.activity.BossAttack.BossAttackCtl").getInstance()

function BossAttackBossMarch:ctor()
    local data = BossAttackCtl:getData()
    if table.isNilOrEmpty(data) then
        return
    end
    self.data = data
    self.marchTag = 0
    --出生点，王座之间拉线速度
    local startTileP = WorldController:call("getPointByIndex", tonumber(data.bornPoint or 0))
    local endTileP = WorldController:call("getPointByIndex", tonumber(data.thronePoint or 0))
    self.endPointMap = WorldController:call("getViewPointByTilePoint", endTileP)
    local startPointMap = WorldController:call("getViewPointByTilePoint", startTileP)
    local totalTime = tonumber(data.pathNeedTime or 0) * 60 * 1000
    local distance = ccpDistance(startPointMap, self.endPointMap)
    self.speed = math.max(distance / totalTime ,1)
    self.maxHP = tonumber(data.maxHP)
    self.bossId = data.bossId
    self.curPoint = 0
    self.resLines = {}
    self.refreshResLineDelay = 0
    self:schedule()
end


function BossAttackBossMarch:schedule()
    local function update(dt) self:update(dt) end 
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
end

function BossAttackBossMarch:unSchedule()
    cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
end
function BossAttackBossMarch:getIsInEye(index)
    index = tonumber(index)
    local uiComponent = UIComponent:call("getInstance")
    local eyeX = uiComponent:getProperty("m_xCoordText"):call("getString")
    local eyeY = uiComponent:getProperty("m_yCoordText"):call("getString")
    local curPoint = WorldController:call("getPointByIndex", index)
    local dis = ccpDistance(ccp(eyeX,eyeY), curPoint)
    return  dis < 15
end
function BossAttackBossMarch:update(dt)
    if self.marchTag == 0 then
        self.marchTag = WorldController:call("getMarchTag")
    end
    -- 视野内更新
    local isMoveEnd ,curViewPoint = BossAttackCtl:getCurMarchViewPoint(self.data)
    if  isMoveEnd or tonumber(self.data.curHP) <=0  then
        self:clearMarch()
        return
    end
    self.curPointMap = curViewPoint
    local marchNode = WorldMapView:call("getMarchNodeByTag", self.marchTag)
    if type(marchNode) == "number" then
        return
    end
    if not marchNode then
        marchNode = self:createMarchNode()
    end
    marchNode:setPosition(curViewPoint.x, curViewPoint.y)
    
   
    if self:getIsInEye( self.data.curPoint)  and self.curPoint ~= self.data.curPoint  then
        self.refreshResLineDelay = self.refreshResLineDelay + dt
        if self.refreshResLineDelay > 0.5 then
            self.refreshResLineDelay = 0
            self.curPoint = self.data.curPoint
            --资源线更新
           self:refreshResourceLine(self.data.curPoint)
        end

    end
    self:refreshMarchLine() 
   
    --self:followTarget(marchNode)
end
function BossAttackBossMarch:followTarget(marchNode)
    local x, y = marchNode:getPosition()
    local mapNode = WorldController:call("getMapNode")
    if mapNode then
        local scaleX = mapNode:getScaleX()
        local scaleY = mapNode:getScaleY()
        local finalX = halfWinSize.width - x * scaleX
        local finalY = halfWinSize.height - y * scaleY
        WorldController:call("setMapPos", ccp(finalX, finalY))
    end
end

function BossAttackBossMarch:createMarchNode()
    local mapMarchNode =  WorldMapView:call("getMapMarchNode")
    --创建资源线node
    local resLineNode = cc.Node:create()
    mapMarchNode:addChild(resLineNode)
    self.resLineNode = resLineNode
    local marchNode = cc.Node:create()
    mapMarchNode:addChild(marchNode)
    --创建boss
    BossAttackCtl:addBossSpine(self.bossId,marchNode,false)
    --创建血条
    self:createBlood(marchNode)
    marchNode:setTag(self.marchTag)
    return marchNode
end
function BossAttackBossMarch:createBlood(marchNode)
    local bloodNode = cc.Node:create()
    marchNode:addChild(bloodNode)
    local picbg = CCLoadSprite:call("createSprite", "hp_bg_icon.png")
    local hp = CCLoadSprite:call("createSprite", "hp_icon.png")
    hp:setAnchorPoint(0,0.5)
    bloodNode:addChild(picbg)
    bloodNode:addChild(hp)
    hp:setPositionX(-114)
    self.hpSpr = hp
    local namebg = CCLoadSprite:call("createSprite", "name_bg.png")
    namebg:setPositionY(30)
    bloodNode:addChild(namebg)
    local name = getLang(CCCommonUtilsForLua:call("getPropById", self.bossId, "name"))
    local namelb =  cc.Label:createWithSystemFont(name, "Helvetica", 16, cc.size(0.0, 0))
    namelb:setColor(cc.c3b(255, 250, 230))
    namelb:setPositionY(namebg:getPositionY())
    bloodNode:addChild(namelb)

    local bloodlb =  cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0, 0))
    self.bloodlb = bloodlb
    marchNode:addChild(bloodlb)
    self:refreshBlood(self.data.curHP)
end
function BossAttackBossMarch:refreshMarchLine()
    local src = self.curPointMap
    local dst = self.endPointMap
    local marchLine = WorldMapView:call("getMarchLineByTag", self.marchTag)
    if not marchLine then 
        marchLine = CCLineBatchedSprite:call("createForLua", "foot64.png", src, dst, 40, self.speed)
        marchLine:setColor(cc.c3b(0, 255, 0))
    
        marchLine:setTag(self.marchTag)
        WorldMapView:call("addMarchLine", marchLine)
        
    elseif  self.curPoint ~= self.data.curPoint then
        marchLine:call("updateStartAndEnd", src, dst)
    end
    return marchLine
end

function BossAttackBossMarch:refreshBlood(curHP)
    if not self.bloodlb or not self.hpSpr then return end
    local perStr = string.format("%.2f", curHP*100/self.maxHP)
    self.bloodlb:setString(perStr.."%")
    self.hpSpr:setScaleX(curHP/self.maxHP)
end
function BossAttackBossMarch:refreshResourceLine(pointId)
    local ResourceTilePoints = WorldController:call("getWorldPointsByType",pointId , 10, WorldCityType.ResourceTile)
    local tbl = string.split(ResourceTilePoints, ";")
    if table.isNilOrEmpty(tbl) then
		return
	end
    local maxNum = #tbl
    if maxNum > 10 then
        maxNum = 10
    end
    local resPos = ccp(self.resLineNode:getPositionX(),self.resLineNode:getPositionY())
    local point = WorldController:call("getPointByIndex", pointId)
    local dst = WorldController:call("getViewPointByTilePoint", point)
    dst.y = dst.y + 50
    local len  = 0
    for i, pos in pairs(tbl) do
        local endPos = tonumber(pos)
        if endPos  then
            local endPoint = WorldController:call("getPointByIndex", endPos)
            local src = WorldController:call("getViewPointByTilePoint", endPoint)
           
            if  not self.resLines[i] then
                local blueLine = CCLineBatchedSprite:call("createForLua", "pthunder128.png", src, dst, 128, 128)
                self.resLineNode:addChild(blueLine)
                self.resLines[i] = blueLine
            end
            self.resLines[i]:setVisible(true)
            self.resLines[i]:call("updateStartAndEnd", src, dst)
            len = len + 1
        end
    end
    local resNum = #self.resLines
    if  len < resNum then
        for i= len + 1,resNum do
            self.resLines[i]:setVisible(false)
        end
    end
   
end
function BossAttackBossMarch:clearMarch()
    local world = WorldMapView:call("instance")
    if not world then return end
    
    local drawRoadNode = world:call("getDrawRoadNode")
    if drawRoadNode then
        drawRoadNode:removeChildByTag(self.marchTag)
    end

    local marchNode = world:call("getMapMarchNode")
    if marchNode then
        marchNode:removeChildByTag(self.marchTag)
    end
    if  self.resLineNode then
        self.resLineNode:removeFromParent()
        self.resLineNode = nil
    end
    --world:call("eraseAvatarMarchNode", self.marchTag)
    self:unSchedule()
end




return BossAttackBossMarch
