
local SmallBallGameXmlMap = class('SmallBallGameXmlMap', cc.Node)
local BallGameXmlTile = class('BallGameXmlTile', cc.Node)
local BallGameCtl = require("game.SmallGame.BallGame.SmallBallGameCtl").getInstance()
local BallGameConst = require("game.SmallGame.BallGame.SmallBallGameConst")
local Utils = Drequire('game.formationTrain.utils.Utils')
function SmallBallGameXmlMap:create(size)
    local view = SmallBallGameXmlMap.new(size)
    if view:initView() then
        return view
    end
end
function SmallBallGameXmlMap:ctor(size)
    self:setContentSize(size)
    self.mapSize = size
   
    self.gameConfig = BallGameCtl:getGameConfig()
    self.tiles = {}
    self.curMapconfig =  self.gameConfig:getMapConfig(BallGameCtl.curLevel)
    self.startTilePT ,self.direct = self.gameConfig:getPlayerBegin(BallGameCtl.curLevel)
end
function SmallBallGameXmlMap:initView()
    self:refreshMap()
    self:refreshPlayer( self.startTilePT,self.direct)
    return true
end
function SmallBallGameXmlMap:refreshPlayer(tilePT,direct)
    if not self.player then
     
        local player =   Utils.createSpineLocal("Spine/smallGame/ren", "show","smallGame/sk_ren")
        -- utils.createSpine( "ren","show")
        self:addChild(player)
        player:setAnchorPoint(0.5,0)
        self.player = player
        local function animationCallBack( event )
            if event and event.animation == "show" then
                player:setAnimation(0, "idle"..direct,true)
            end   
        end 
        player:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
    end
    local pt = self:convertTileToPT(tilePT)
    self.player:setPosition(ccp(pt.x + BallGameConst.TILE_WIDTH/2,pt.y - BallGameConst.TILE_WIDTH))
    local pid = self.gameConfig:getPIDByPos(tilePT)
    if self.tiles[pid] and  self.curMapconfig[pid]then
        self.curMapconfig[pid].isCrossed = true
        self.tiles[pid]:setTileCross( self.curMapconfig[pid])
    end
end
function SmallBallGameXmlMap:setPlayerAni(aniName)
    if self.player then
        self.player:setAnimation(0, aniName, true)
    end
end
function SmallBallGameXmlMap:refreshMap()
   for k,v in pairs(self.curMapconfig) do
        if not self.tiles[k] then
            local tile = BallGameXmlTile:create()
            self:addChild(tile)
            self.tiles[k] = tile
            tile:setPosition(self:convertTileToPT(v.tilePos))
        end
        self.tiles[k]:refreshTile(v)
    end
end
--[[
    @desc: 根据手指滑动方向，起始点，找到运动的结束点
    --@startTilePT:起始点
	--@direct: 手指滑动方向
    --@stepLimit:步数限制 默认每一关卡配置的move字段限制
]]
function SmallBallGameXmlMap:findEndTilePos(startTilePT,direct,stepLimit)
    local DIRECT = BallGameConst.DIRECT
    local value = (direct == DIRECT.DOWN or direct == DIRECT.RIGHT) and 1 or -1
    local xy = (direct == DIRECT.LEFT or direct == DIRECT.RIGHT ) and "y" or "x"
    local crossTileNum = 0
    startTilePT[xy] = startTilePT[xy] + value
    local function donext()
        crossTileNum = crossTileNum +1
        local PID = self.gameConfig:getPIDByPos(startTilePT)
        table.insert( self.crossedTilePID,PID)
        if  self.curMapconfig[PID] then
            self.curMapconfig[PID].isCrossed = true
        end
        startTilePT[xy] = startTilePT[xy] + value
    end
    local moveLimit = stepLimit or tonumber(self.gameConfig:getLevelConfigByLv(BallGameCtl.curLevel).move or 100)
    while not self:isOutOfRange( startTilePT) and self:isCross(startTilePT) and crossTileNum < moveLimit  do
          donext()
    end
    --记录使人停下的格子执行行为事件
    local actionPT = ccp(startTilePT.x,startTilePT.y)
    --因为限制步数停下来的 不触发事件
    if crossTileNum >= moveLimit then
        actionPT = nil
    end
    if  self:isTileOcuppy(startTilePT) then
        --格子占位
        donext()
    end
    startTilePT[xy] = startTilePT[xy] - value
    return startTilePT,crossTileNum,actionPT
end
--匀速运动
function SmallBallGameXmlMap:startMove(direct,moveEndCallBack,stepLimit)
    self.crossedTilePID = {}
    local endTilePT,crossNum,actionTilePT= self:findEndTilePos(self.startTilePT,direct,stepLimit)
 
    if crossNum == 0 then
        self:startEvent(actionTilePT)
        return false
    end
    --人移动
    local endPT = self:convertTileToPT(endTilePT)
    local PT = ccp(endPT.x + BallGameConst.TILE_WIDTH/2,endPT.y - BallGameConst.TILE_WIDTH)
    local time = BallGameConst.PLAYER_MOVE_TIME * crossNum 
    local action = cc.MoveTo:create(time,PT)
    local callFunc = cc.CallFunc:create(function ()
        self:setPlayerAni("idle"..direct)
        self.startTilePT = endTilePT
        if moveEndCallBack then
            moveEndCallBack()
        end
        self:startEvent(actionTilePT)
    end)
    self.player:stopAllActions()
    self.player:runAction(cc.Sequence:create(action,callFunc))
    self:setPlayerAni("move"..direct)
    --格子通过标记
    for i,PID in ipairs(self.crossedTilePID) do
        if  self.tiles[PID] then
            local time = i* BallGameConst.PLAYER_MOVE_TIME
            local delayTime = cc.DelayTime:create(time)
            local callFunc1 = cc.CallFunc:create(function ()
            
                self.tiles[PID]:setTileCross(self.curMapconfig[PID])
            end)
            self.tiles[PID]:stopAllActions()
            self.tiles[PID]:runAction(cc.Sequence:create(delayTime,callFunc1))
        end
    end
    return true
end

function SmallBallGameXmlMap:onEnter() 
end

function SmallBallGameXmlMap:onExit()
end
function SmallBallGameXmlMap:convertPTToTile(PT)
    local tileY = math.floor((PT.x)/BallGameConst.TILE_WIDTH)
    local tileX = math.floor((self.mapSize.height - PT.y)/BallGameConst.TILE_HEIGHT)
    return ccp(tileX,tileY)
end
function SmallBallGameXmlMap:convertTileToPT(tilePT)
    local x = (tilePT.y-1)*BallGameConst.TILE_WIDTH
    local y = self.mapSize.height-(tilePT.x-1)*BallGameConst.TILE_HEIGHT
    return ccp(x,y)
end
--是否能通过
function SmallBallGameXmlMap:isCross(tilePT)
    local PID = self.gameConfig:getPIDByPos(tilePT)
    return self.curMapconfig[PID] and self.curMapconfig[PID].collision == "0"
end
--格子不能通过但是可以占位
function SmallBallGameXmlMap:isTileOcuppy(tilePT)
    local PID = self.gameConfig:getPIDByPos(tilePT)
    if  self.curMapconfig[PID] then
        return self.curMapconfig[PID].collision == "1"
    end
    return false
end
function SmallBallGameXmlMap:isOutOfRange(tilePT)
    if tilePT.x < 1 or tilePT.x > BallGameConst.ROW then
        return true
    end
    if tilePT.y < 1 or tilePT.y > BallGameConst.COLUMN then
        return true
    end
    return false
end
--开始行为逻辑
function SmallBallGameXmlMap:startEvent(actionTilePT)
    if not actionTilePT then return end
    local actionPID = self.gameConfig:getPIDByPos(actionTilePT)
    local actionConfig = self.curMapconfig[actionPID]
    if not actionConfig or  not actionConfig.res then
        return
    end
    local resConfig = self.gameConfig:getMapResConfigById(actionConfig.res)
    if not resConfig or not resConfig.actionid then
        return
    end
    self:doAction(resConfig.actionid)
end
--开始行为链
function SmallBallGameXmlMap:doAction(actionId)
    local actionConfig =  self.gameConfig:getActionConfigById(actionId)
    if not actionConfig then return end
    local actionType = actionConfig.type
    if self["actionType"..actionType] then
        self["actionType"..actionType](self,actionConfig.para1,actionConfig.para2,function ()
               self:actionFinish(actionConfig)
            end)
    end
end
--行为完成
function SmallBallGameXmlMap:actionFinish(actionConfig)
    if not actionConfig.nextid or  actionConfig.nextid == "" then
        return
    end
    self:doAction(actionConfig.nextid)
end
--行为逻辑---------------------
--人死亡
function SmallBallGameXmlMap:actionType1()
   --播放人死亡动画
   --通知游戏结束
   CCSafeNotificationCenter:postNotification("MSG_BALL_GAME_END",CCString:create("1"))
end
--朝某个方向移动X步
function SmallBallGameXmlMap:actionType2(para1,para2,endcallBack)
    local step = tonumber(para2)
    local direct = tonumber(para1)
    self:startMove(direct,function ()
        if endcallBack then
            endcallBack()
        end
        --判断游戏成功失败
        CCSafeNotificationCenter:postNotification("MSG_BALL_GAME_END")
    end,step)
    

end
--刷新人到某个坐标
function SmallBallGameXmlMap:actionType3(para1,para2,endcallBack)
    para1 = string.split(para1,",")
    local targetPT = ccp(tonumber(para1[1]),tonumber(para1[2])) 
    self:refreshPlayer(targetPT)
    self.startTilePT = targetPT
    if endcallBack then
        endcallBack()
    end
end
--改变格式是否可通过状态
--@para1 格子坐标|格子坐标
--@para2 格子坐标相应的状态|状态（0可通过，255不可通过）
function SmallBallGameXmlMap:actionType4(para1,para2,endcallBack)
    para1 = string.split(para1,"|")
    para2 = string.split(para2,"|")
    for i,v in ipairs(para1) do
        local temp = string.split(v,",")
        local pos = ccp(tonumber(temp[1]),tonumber(temp[2]))
        local PID = self.gameConfig:getPIDByPos(pos)
        if self.curMapconfig[PID] then
            self.curMapconfig[PID].collision = para2[i] or "0"
        end
    end
    if endcallBack then
        endcallBack()
    end
end
--改变格子资源
--@para1 格子坐标|格子坐标
--@para2 格子资源ID|资源ID(0删除资源)
function SmallBallGameXmlMap:actionType5(para1,para2,endcallBcak)
    para1 = string.split(para1,"|")
    para2 = string.split(para2,"|")
    for i,v in ipairs(para1) do
        local temp = string.split(v,",")
        local pos = ccp(tonumber(temp[1]),tonumber(temp[2]))
        local PID = self.gameConfig:getPIDByPos(pos)
        if self.curMapconfig[PID] then
            self.curMapconfig[PID].res = para2[i] 
        end
        if self.tiles[PID] then
            self.tiles[PID]:refreshTile(self.curMapconfig[PID])
        end
    end
    if endcallBcak then
        endcallBcak()
    end
end

--对话行为
function SmallBallGameXmlMap:actionType6(para1,para2,endcallBcak)

    local view = Drequire("game.BallGame.BallGameGuideDialog"):create(para1,function ()
            if endcallBcak then
               endcallBcak()
            end
    end)
    PopupViewController:addPopupView(view)
end

------------------------------
------------------------------
function BallGameXmlTile:create()
    local view = BallGameXmlTile.new()
    utils.getExtendClass( "Template_ui" ):create(view,"BallGameXmlTile.ccbi",0,nil,true,{})
    view:initTile() 
    return view
end
function BallGameXmlTile:initTile()
    self:setAnchorPoint(0,1)
    self.gameConfig = BallGameCtl:getGameConfig()
end
function BallGameXmlTile:refreshTile(config)
    self.ui.m_sprTile:setVisible(false)
    self.ui.m_sprItem:setVisible(false)
    if config.tilePic then
        --地砖
        self.ui.m_sprTile:setVisible(true)
        self:setSpritePic(self.ui.m_sprTile,config.tilePic)
    end
    if config.res then
        --物品 或 空地资源
        local res =  self.gameConfig:getMapResConfigById(config.res)
        local spr = config.type == BallGameConst.TILE.TYPE_0 and self.ui.m_sprTile or self.ui.m_sprItem
        spr:setVisible( config.res ~= "0")
        if config.res ~= "0" then
            self:setSpritePic(spr,res.resname)
            self:setSpriteToArea(spr,res.area)
        end
    end
    self:setTileCross(config)
    local isHide = cc.UserDefault:getInstance():getBoolForKey("LOCAL_HIDE_POS", true)
    local isVisible =  LUA_DEBUG == 1 and not isHide
    self.ui.m_lbPID:setVisible(isVisible)
    if isVisible then
       self.ui.m_lbPID:setString(config.tilePos.x..","..config.tilePos.y)
    end
end
function BallGameXmlTile:setSpriteToArea(spr,area)
    local area = string.split(area,",") 
    local limitSize = cc.size(BallGameConst.TILE_WIDTH * tonumber(area[1]),BallGameConst.TILE_HEIGHT * tonumber(area[2]))
    local size = spr:getContentSize()
    local scaleX = limitSize.width / size.width
    local scaleY = limitSize.height / size.height
    local scale = scaleX > scaleY and scaleY or scaleX
    spr:setScale(scale)
end

function BallGameXmlTile:setSpritePic(spr,picName)
    local sf = CCLoadSprite:call("getSF", picName..".png") 
    spr:setSpriteFrame(sf)
end
function BallGameXmlTile:setTileCross(config)
    if config.isCrossed then
        self:setSpritePic(self.ui.m_sprTile,config.tilePic.."1")
        self:setAni()
    end
end
function BallGameXmlTile:setAni()
    --播动画
   
    local function createAni(name,isLoop)
        if not self[name] then
            self[name] = Utils.createSpineLocal("Spine/smallGame/"..name,"animation","smallGame/sk_"..name)
            --utils.createSpine( name,"animation")
            if self[name] then
                local size = self:getContentSize()
                local x = size.width/2
                local y = size.height/2
                self:addChild(self[name])
                self[name]:setPosition(ccp(x,y))
                self[name]:setAnimation(0, "animation", isLoop) 
            end
            
        end
    end
    createAni("tile1",false)
    createAni("tile2",true)

end
return SmallBallGameXmlMap
