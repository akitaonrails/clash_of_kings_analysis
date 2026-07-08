-- 巨龙S10屏幕上的标记
local DragonBattleCommandMarkNode = class("DragonBattleCommandMarkNode", function()
    return cc.Layer:create()
end)
local DBTerritorialWarCarriageController = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarCarriageController")
	            
function DragonBattleCommandMarkNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self, "DragonBattleCommandMarkNode.ccbi", 0, nil, true,
    nil)
    
    self:initNode()
end

function DragonBattleCommandMarkNode:refreshCell(info)
    self.info = info 
    self.ui.m_sprIcon:setSpriteFrame(self.dbs10Ctrl:getCommandMarkBgById(atoi(info.mark)))
    self.ui.m_sprIcon:setScale(40/self.ui.m_sprIcon:getContentSize().width)
    self:updataCommandMarkDirection()
end

function DragonBattleCommandMarkNode:updataCommandMarkDirection()
    self.point = WorldController:call("getPointByIndex", atoi(self.info.pointId))
    if not string.isNilOrEmpty(self.info.carriageUuid) then
        self.point = DBTerritorialWarCarriageController.getInstance():getDBTWCarriagePos(nil,self.info)
    end
    local winSize = cc.Director:getInstance():getWinSize()
    local halfWinSize = cc.size(winSize.width / 2, winSize.height / 2)
    local instance = WorldMapView:call("instance")
    self:setPosition(cc.p(-1000,-2000))
    if instance then
        local _view = instance:call("getHFViewport")
        if _view then
            local newViewPoint = _view:call('getCurrentCenterGridPoint')
            local pos = WorldController:call("getViewPointByTilePoint", self.point)
            local vs = cc.p(newViewPoint.x-pos.x,newViewPoint.y-pos.y)
            if ((math.abs(vs.x) > halfWinSize.width or math.abs(vs.y) > halfWinSize.height)) then
                local rotate = 90.0 - math.atan2(vs.y, vs.x)/ math.pi * 180.0
                self:setRotation(rotate)

                local center = cc.p(halfWinSize.width, halfWinSize.height)
                local corner = cc.p(0, 0)
                local position = cc.p(0, 0)
                    
                local pointerSqure = 60.0
                local directionLBPoint = cc.p(0, 105)
                local directionRTPoint = cc.p(winSize.width-60, winSize.height - 75 - 82)
                if CCCommonUtilsForLua:isIosAndroidPad() then
                    pointerSqure = 120.0
                    directionLBPoint = cc.p(0, 254)
                    directionRTPoint = cc.p(winSize.width-140, 1933)
                end
                
                if (vs.x >= 0 and vs.y >= 0) then
                    -- left bottom
                    corner = ccp(pointerSqure+directionLBPoint.x, pointerSqure+directionLBPoint.y)
                elseif (vs.x >= 0 and vs.y < 0) then
                    -- left top
                    corner = ccp(directionLBPoint.x + pointerSqure,directionRTPoint.y - pointerSqure)
                elseif (vs.x < 0 and vs.y >= 0) then
                    -- right bottom
                    corner = ccp(directionRTPoint.x - pointerSqure,directionLBPoint.y + pointerSqure)
                else 
                    -- right top
                    corner = ccp(directionRTPoint.x-pointerSqure, directionRTPoint.y-pointerSqure)
                end
                    
                local diff = cc.p(center.x - corner.x, center.y - corner.y)
                if (vs.y == 0 or math.abs(diff.x/diff.y) <= math.abs(vs.x/vs.y)) then
                    position.x = corner.x
                    if(vs.x == 0)then
                        vs.x = 1
                    end
                    position.y = center.y - diff.x * vs.y/vs.x
                else 
                    position.y = corner.y
                    position.x = center.x - diff.y * vs.x/vs.y
                end
                self:setPosition(position)

            end
        end
    end
end

function DragonBattleCommandMarkNode:initNode()
    registerTouchHandler(self)
    self:setSwallowsTouches(true)
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
end

function DragonBattleCommandMarkNode:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    if touchInside(self.ui.m_sprIcon, x, y) then
        return true
    end
    return false
end

function DragonBattleCommandMarkNode:onTouchMoved(x, y)
    
end

function DragonBattleCommandMarkNode:onTouchEnded(x, y)
    if  isTouchInside(self.ui.m_sprIcon, x, y) 
    and ccpDistance(self.touchPoint, ccp(x, y)) <= 10  then
        if SceneController:call("getCurrentSceneId") == 11 then
            if not string.isNilOrEmpty(self.info.carriageUuid) then
                DBTerritorialWarCarriageController.getInstance():gotoWorldDBTWCarriage(nil, self.info)
            else
                WorldMapView:call("gotoTilePoint", self.point)
            end
            self:runAction(utils.getDelayAction(2.0, function ()
                postNotification("MsgWorldMapUpdateCommandMarkNodeDirection")
            end))
        end
    end
end

function DragonBattleCommandMarkNode:update()
    if not string.isNilOrEmpty(self.info.carriageUuid) then
        self:updataCommandMarkDirection()
    end
end

function DragonBattleCommandMarkNode:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    registerScriptObserver(self, self.updataCommandMarkDirection, "MsgWorldMapUpdateCommandMarkNodeDirection")
end

function DragonBattleCommandMarkNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, "MsgWorldMapUpdateCommandMarkNodeDirection")
end

return DragonBattleCommandMarkNode