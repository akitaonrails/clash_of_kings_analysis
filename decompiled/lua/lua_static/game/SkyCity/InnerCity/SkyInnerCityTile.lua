-- 花园系统内城tile
local SkyInnerCityTile = class("SkyInnerCityTile",
    function()
        return cc.Layer:create()
    end
)

local tileWidth = 164
local tileHeight = 84

local TILE_TYPE = {
    GROUND = 1,
    DECORATION = 2,
}

local SkyInnerCityCtrl = require("game.SkyCity.InnerCity.SkyInnerCityCtrl").getInstance()

SkyInnerCityTile.__index = SkyInnerCityTile
function SkyInnerCityTile:create(params, pos)
    CCLoadSprite:call("loadDynamicResourceByName", "SCInnerCity_slow_face")
    CCLoadSprite:call("loadDynamicResourceByName", "SCInnerCity_face")
    local ret = SkyInnerCityTile.new()
    require("game.SkyCity.InnerCity.SkyInnerCityTile_ui"):create(ret)
    if ret then
    ret:initView(params, pos)
    end
    return ret
end

function SkyInnerCityTile:initView(params, pos)
    LuaScriptGuideController:getInstance():addUI("SkyHome_INF_Put", self.ui.m_confirmBtn)
    
    self.params = params
    self.pos = pos
    self.tileIndex = params.tileIndex

    self.parentTileIndex = nil   --主点类型
    self.tileObjData  = nil 

    self.isDecoration = false
    self.rootIns = params.rootIns
    self.parentIns = params.parentIns
    self.parentNode = params.parentNode
    self.placeIndex = params.placeIndex
    self:setZOrder(self.placeIndex)
    self.moveEndIndex = -1
    self.moveEndPos = ccp(0, 0)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.canMove = false
     
    if params.tileType == TILE_TYPE.GROUND then
        self:setCityPic()
    else
        self:setDecoration()
    end 
end

function SkyInnerCityTile:addTeleportBeginAni(range)
    self.ui.m_nodePar:removeAllChildren()
    for k = 1, 4 do
        local par = ParticleController:call("createParticle", 'CityMoveUI_' .. k)
        par:setScale(0.5 * tonumber(range))
        if range == "2" then 
            par:setPositionY(tileHeight/2)
        end 
        
        self.ui.m_nodePar:addChild(par)
    end
end

function SkyInnerCityTile:addTeleportEndAni()
    self.ui.m_nodePar:removeAllChildren()
   
    for k = 4, 6 do
        local par = ParticleController:call("createParticle", 'CityMove_' .. k)
        self.ui.m_nodePar:addChild(par)
    end
end

function SkyInnerCityTile:setCityPic()
    self.ui.m_sprDecoration:setVisible(false)
    self:updataPicOpacity(0)
    -- self.ui.m_lblPos:setString(self.params.x .. "," .. self.params.y)
    -- self.ui.m_lblIndex:setString(self.tileIndex)
end

function SkyInnerCityTile:updataPicOpacity(num)
    self.ui.m_sprCityTile:setOpacity(num)
end

function SkyInnerCityTile:setTileData(index,data)
    if data then 
        self.tileObjData  = data
        self.parentTileIndex = index
        self.isDecoration = true
    else 
        if self.tileObjData then 
            self.tileObjData  = nil 
        end 
        if self.parentTileIndex then 
            self.parentTileIndex  = nil 
        end 

        self.isDecoration = false
        self.ui.m_sprDecoration:setFlipX(false)
        self.ui.m_sprDecoration:setSpriteFrame(utils.getSafeSpriteFrame("SC_IC_tile.png", "blankFrame.png"))
        self.ui.m_sprDecoration:setPositionY(42)
    end 

end 

function SkyInnerCityTile:setVicePointAction()
   -- self.ui.m_sprCityTile:setVisible(true)
    self.ui.m_sprDecoration:setVisible(true)
    -- local disappear = function ()
    --     self.ui.m_sprCityTile:setVisible(false)
    --     self:setCityPic()
    -- end
    -- local cf_dis = cc.CallFunc:create(disappear)
     
    -- local appear = function ()
    --     self.ui.m_sprDecoration:setVisible(true)
    -- end 
    -- local cf_ap = cc.CallFunc:create(appear)
    -- local seq = {cf_dis,cc.DelayTime:create(1),cf_ap}
    -- self:runAction(cc.Sequence:create(unpack(seq)))

end  
function SkyInnerCityTile:setDecoration(data, aniType)
    local disappear = function ()
        self.ui.m_sprCityTile:setVisible(false)
        self:setCityPic()
    end
    local cf_dis = cc.CallFunc:create(disappear)

    local appear = function ()
        if not table.isNilOrEmpty(data) 
        and not table.isNilOrEmpty(data.config) then 
        
            self.ui.m_sprDecoration:setVisible(true)
            local sprite  = utils.getSafeSpriteFrame(string.format("%s.png", data.config.img), "blankFrame.png")
           -- sprite:setAnchorPoint(ccp(0.5,0))
             
            
            self.ui.m_sprDecoration:setSpriteFrame(sprite)

            if data.flip == "1" then 
                self.ui.m_sprDecoration:setFlipX(true)
            else 
                self.ui.m_sprDecoration:setFlipX(false)
            end 
            
            local size = self.ui.m_sprDecoration:getContentSize()

            
            if data.config.massif == "2" then 
                self.ui.m_sprDecoration:setPositionY(tileHeight)
            else 
                self.ui.m_sprDecoration:setPositionY(42)
            end 
            
            -- self.ui.m_sprDecoration:setScale(140/self.ui.m_sprDecoration:getContentSize().width)
            self.isDecoration = true
        end
    end
    local cf_ap = cc.CallFunc:create(appear)

    local tp_1 = function ()
        self:addTeleportBeginAni(data.config.massif)
    end

    local cf_tp1 = cc.CallFunc:create(tp_1)

    local tp_2 = function ()
        self:addTeleportEndAni()
        self.parentIns.isInAni = false
    end

    self.tileObjData  = data

    local cf_tp2 = cc.CallFunc:create(tp_2)

    self:stopAllActions()

    if aniType == 1 then -- 放置动画
        self.parentIns.isInAni = true
        local seq = {cf_dis, cf_tp1, cc.DelayTime:create(1), cf_ap, cf_tp2}
        self:runAction(cc.Sequence:create(unpack(seq)))
    elseif aniType == 2 then -- 收起动画
        local seq = {cf_dis, cf_tp2}
        self:runAction(cc.Sequence:create(unpack(seq)))
    else --无动画
        disappear()
        appear()
    end
end

function SkyInnerCityTile:showSelectFrame(isShow, color, moveEndIndex)
    -- 数据还原
    self.ui.m_moveFrame:setVisible(isShow)
    self.ui.m_moveFrame:setPosition(cc.p(0, 0))
    self.ui.m_nodeMove:setVisible(false)
    self:setPosition(self.pos)
    self.canMove = false
    self:setZOrder(self.placeIndex)
    self.moveEndPos = ccp(0, 0)
    self.ui.m_moveFrame:setScale(1)
    -- 新数据
    if color == 1 then -- 移动
      
        self.ui.m_moveFrame:setSpriteFrame(utils.getSafeSpriteFrame("SC_IC_dikuai_yidong2.png", "blankFrame.png"))
        if self.tileObjData and self.tileObjData.config.massif == "2" then 
            self.ui.m_moveFrame:setScale(2)
        end 
        self.ui.m_nodeMove:setVisible(true)
        self:setZOrder(100)
        self.canMove = true
        self:reDraw(moveEndIndex)
    elseif color == 2 then -- 绿
        self.ui.m_moveFrame:setSpriteFrame(utils.getSafeSpriteFrame("SC_IC_dikuai_lv4.png", "blankFrame.png"))
    else -- 红
        -- 只有主点绘制
        self.ui.m_moveFrame:setSpriteFrame(utils.getSafeSpriteFrame("SC_IC_dikuai_hong4.png", "blankFrame.png"))
    end
end

function SkyInnerCityTile:getMovePoint (x, y)
    local size = cc.Director:getInstance():getIFWinSize()
    local top = size.height - 140
    local down = 180
    local left = tileWidth / 2
    local right = size.width - tileWidth / 2
    local pos = cc.p(x, y)
    local newPos = self.rootIns.uiNode:convertToNodeSpace(pos)
    local dx = 0
    local dy = 0
    if newPos.x < left then
        dx = left - newPos.x
    elseif newPos.x > right then
        dx = right - newPos.x
    end
    
    if newPos.y < down then
        dy = down - newPos.y
    elseif newPos.y > top then
        dy = top - newPos.y
    end
    
    return ccp(dx, dy)
end

function SkyInnerCityTile:refreshShowNode(isDrag, x, y)
    local pt = self:getMovePoint(x, y)
    if 0 ~= pt.x or 0 ~= pt.y then
        -- self:setPosition(cc.pAdd(ccp(self:getPosition()), pt))
        if isDrag then
            local maxMove = 15
            local moveDis = math.sqrt(math.pow(pt.x, 2) + math.pow(pt.y, 2))
            if moveDis > maxMove then
                pt = cc.pMul(pt, maxMove / moveDis)
            end
            
            self:reDraw(nil)
            self.rootIns:moveAddPos(pt)
        end
    else
        self:reDraw(nil)
    end
end

function SkyInnerCityTile:reDraw(moveEndIndex)
    local relativePos = cc.p(0, 0)
    if moveEndIndex ~= nil then
        if not self.parentIns:isDecorationByIndex(moveEndIndex) then
            self.moveEndIndex = moveEndIndex
        else
            self.moveEndIndex = -1
        end
    else
        if self.moveEndPos.x ~=0 and self.moveEndPos.y ~= 0 then
            local tileEndPos = self.parentNode:convertToNodeSpace(self.moveEndPos)
            self:setPosition(tileEndPos)
            self.moveEndIndex, relativePos = self.parentIns:getIndexByPos(self.moveEndPos, tileEndPos)
        end
    end

    if self.tileObjData and self.tileObjData.config.massif == "2" then 

        self.ui.m_moveFrame:setPosition(ccp(relativePos.x,relativePos.y + tileHeight/2))
        local  isVices  =  self.parentIns:isViceTiles(self.moveEndIndex,2)
        self.ui.m_confirmBtn:setEnabled(self.moveEndIndex > 0 and isVices)
        
    else 
        self.ui.m_moveFrame:setPosition(relativePos)
      --  self.ui.m_moveFrame:setPosition(ccp(relativePos.x,relativePos.y + tileHeight/2))
        self.ui.m_confirmBtn:setEnabled(self.moveEndIndex > 0)
    end 
    
 
    
   
end

function SkyInnerCityTile:onEnterFrame()
    
end

function SkyInnerCityTile:onEnter()
    
end

function SkyInnerCityTile:onExit()
    
end

function SkyInnerCityTile:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_spr9Color, x, y) then
        self.touchBeginPos = ccp(x, y)
        self.movingStartPt = ccp(self:getPosition())
        return true
    end
    return false
end

function SkyInnerCityTile:onTouchMoved(x, y)
    if not self.touchBeginPos or not self.canMove then  return end 
    self.isMoving = true
    self.moveEndPos = ccp(x, y)
    -- local addPt = cc.pSub(ccp(x, y), self.touchBeginPos)
    -- self:setPosition(cc.pAdd(self.movingStartPt, addPt))
    self:refreshShowNode(true, x, y)
end

function SkyInnerCityTile:onTouchEnded(x, y)
    if self.canMove
    and not isTouchInside(self.ui.m_spr9Color, x, y) 
    and not self.isMoving 
    and not isTouchInside(self.ui.m_confirmBtn, x, y) then
        self.isMoving = false
        self:onCancelClick()
        return
    end
 
    self.isMoving = false
end

function SkyInnerCityTile:onConfirmClick ()
    if self.moveEndIndex > 0 then
        self.parentIns:reqPlace(self.moveEndIndex)
    end
end

function SkyInnerCityTile:onCancelClick ()
    if self.moveEndIndex > 0 then
    
    end
    gNotifierCenter:trigger("SkyInnerCityView:setInnerCityMode", 1)
end

return SkyInnerCityTile
