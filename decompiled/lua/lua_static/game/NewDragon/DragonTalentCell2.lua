local DragonTalentCell2 = class("DragonTalentCell2", function()
        return cc.Layer:create()
    end
)
DragonTalentCell2.__index = DragonTalentCell2

local Drequire = Drequire
------------------------------------------ DragonTalentCell2 Start --------------------------------------------

function DragonTalentCell2:create(uuid, dragonId, idx,node)
	local view = DragonTalentCell2.new()
    Drequire("game.NewDragon.DragonTalentCell2_ui"):create(view)
	if view:initView(uuid, dragonId, idx, node) == false then
		return nil
	end
  	return view
end

function DragonTalentCell2:initView(uuid, dragonId, idx,node)
    -- Dprint('DragonTalentCell2:initView',uuid, dragonId, idx, node)
    local function onTouch(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_pNode = node
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.uuid = uuid
    self.dragonId = dragonId
    self.talentID = idx
    self.tSprite = nil
    self.curLevel = -1
    self.unlock = nil

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self:reflesh()
    return true
end

function DragonTalentCell2:reflesh()
    local bselect = true
    local manager = DragonActiveSkillManagerNew.getInstance()

    if (self.tSprite == nil) then
        -- 1 加载技能图标
        local spriteName = manager:getPic(self.dragonId, self.talentID)
        local spr = CCLoadSprite:call("createSprite", spriteName)
        self.ui.m_picNode:addChild(spr)
        self.loadSprite = true
        self.tSprite = spr
    end

    local unlock,condition = manager:isUnlock(self.dragonId, self.talentID)
    Dprint('DragonTalentCell2:reflesh unlock',unlock)
    if self.unlock==nil then
        self.unlock = unlock
    end
    if unlock~=self.unlock then
        if (not self.unlock) and unlock then
            self.unlock = unlock
            self.ui.m_nodeParticle1:removeAllChildren()
            for i=1,9 do
                local par = ParticleController:call("createParticle", 'ScienceOut_'..i)
                par:setScale(0.5)
                self.ui.m_nodeParticle1:addChild(par)
            end
        end
    end

    local skillType = tonumber(manager:getSkillType(self.dragonId, self.talentID)) or 0
    Dprint('DragonTalentCell2:reflesh skillType', skillType)
    if skillType>0 then
        local particalName = nil
        local particalNum = 0
        local paritcalScale = 1
        if unlock then
            if skillType==1 then
                particalName = 'SkillGlowR_'
            elseif skillType==2 then
                particalName = 'SkillGlowB_'
            elseif skillType==3 then
                particalName = 'SkillGlowG_'
            end
            particalNum = 4
            paritcalScale = 1.3
        else
            particalName = 'SkillIconGlowW_'
            particalNum = 5
        end
        if particalName then
            self.ui.m_nodeParticle2:removeAllChildren()
            for i=1,particalNum do
                local par = ParticleController:call("createParticle", particalName..i)
                par:setScale(paritcalScale)
                self.ui.m_nodeParticle2:addChild(par)
            end
        end
    end
    if unlock then
        self.ui.m_lockSprite:setVisible(false)
        self.ui.m_colorSprite:setVisible(true)
        CCCommonUtilsForLua:call("setSpriteGray", self.tSprite, false)
    else
        self.ui.m_lockSprite:setVisible(true)
        -- self.ui.m_colorSprite:setVisible(false)
        CCCommonUtilsForLua:call("setSpriteGray", self.tSprite, true)
    end

    local curLevel = manager:getTalentCurLevel(self.dragonId, self.talentID)
    local maxLevel = manager:getTalentMaxLevel(self.dragonId, self.talentID)
    local levelStr = curLevel.."/"..maxLevel
    self.ui.m_numLabel:setString(levelStr)
    -- Dprint('DragonTalentCell2:reflesh self.curLevel',self.curLevel)
    if self.curLevel ~= curLevel then
        if self.curLevel ~= -1 then
            local scale1 = cc.ScaleTo:create(0.2, 1.2)
            local scale2 = cc.ScaleTo:create(0.2, 1.0)
            local seq = cc.Sequence:create(scale1, scale2, nil)
            self.ui.m_numLabel:stopAllActions()
            self.ui.m_numLabel:runAction(seq)
        end
        self.curLevel = curLevel
    end

    self.ui.m_selectSprite:setVisible(false)
end

function DragonTalentCell2:select(selectID)
    local lselectID = selectID:getCString()
    -- Dprint("DragonTalentCell2:selectselectID:"..lselectID)

    -- if (self.talentID == lselectID) then
    --     self.ui.m_selectSprite:setVisible(true)
    -- else
    --     self.ui.m_selectSprite:setVisible(false)
    -- end
end

function DragonTalentCell2:playAniRestTalent()
    if tonumber(self.curLevel) < 1 then return end
    local endPos = self.m_pNode:convertToNodeSpace(cc.p(320, self.m_pNode:getContentSize().height+110))
    local worldPos = self:getParent():convertToWorldSpace(cc.p(self:getPositionX()+90,self:getPositionY()+110))
    local startPoint = self.m_pNode:convertToNodeSpace(worldPos)

    local randFunc = math.random

    local toX = endPos.x
    local toY = endPos.y
    local m_flyX = startPoint.x
    local m_flyY = startPoint.y   
    local endPoint = cc.p(endPos.x, endPos.y)

    for i=0,8,1 do
        local pNode = CCNode:create()
        pNode:setPosition(startPoint)
        local angle = cc.pGetAngle(startPoint, endPoint)
        local angle2 = math.abs(angle)
        local ball = CCLoadSprite:createSprite("skill_fly_ball.png")
        pNode:addChild(ball,1000)
        local sc1 = cc.Sequence:create(cc.DelayTime:create(0.3),cc.ScaleTo:create(0.5, 0.3))
        local sc2 = cc.Sequence:create(cc.DelayTime:create(0.3),cc.FadeOut:create(0.5))
        local swp = cc.Spawn:create(sc1,sc2)
        ball:runAction(swp)

        local beziercofig = {}
        local rand = randFunc(1,100)
        if (rand%2==0) then
            beziercofig[1] = cc.p(m_flyX+randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX+randFunc(30,60),toY)
        else
            beziercofig[1] = cc.p(m_flyX-randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX-randFunc(30,60),toY)
        end
        if (angle2<15) then
            angle = 0
        else
            angle = 90-angle
        end
        local useFactor = (toY - m_flyY) / 400.0
        useFactor = math.max(useFactor, 1)

        local useTime = 0.5 + i * 0.08
        beziercofig[3] = endPoint
        local forward = cc.BezierTo:create(useTime, beziercofig)
        forward = tolua.cast(forward, "cc.ActionInterval")
        local s1 = cc.Sequence:create(forward ,cc.DelayTime:create(0.05))
        local s2 = cc.Sequence:create(cc.RotateTo:create(useTime*0.7, angle))
        local sp = cc.Spawn:create(s1,s2)
        pNode:runAction(sp)
        self.m_pNode:addChild(pNode,10000)
    end
end

function DragonTalentCell2:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_colorSprite, x, y) then
        self.touchX = x
        self.touchY = y
        return true
    end
    return false
end

function DragonTalentCell2:onTouchMoved(x, y)
end

function DragonTalentCell2:onTouchEnded(x, y)
    if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) < 50 then
        CCSafeNotificationCenter:call("postNotification", "dragonTalentIconCell_selected", CCString:create(self.talentID))
    end
end

function DragonTalentCell2:onEnter( )
  -- MyPrint("DragonTalentCell2:onEnter")
  local function onSelect( ref )
    self:select(ref)
  end
  local handler = self:registerHandler(onSelect)
  CCSafeNotificationCenter:registerScriptObserver(self, handler, "dragonTalentIconCell_selected")

  local function onRefresh( ref )
    self:reflesh()
  end
  local handler1 = self:registerHandler(onRefresh)
  CCSafeNotificationCenter:registerScriptObserver(self, handler1, "dragonTalentCell_reflesh1")

  local function onReset( ref )
      self:playAniRestTalent( )
  end
  local handler2 = self:registerHandler(onReset)
  CCSafeNotificationCenter:registerScriptObserver(self,handler2,"dragonTalentCell_reset")
end

function DragonTalentCell2:onExit( )
  CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonTalentIconCell_selected")
  CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonTalentCell_reflesh1")
  CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonTalentCell_reset")
end

return DragonTalentCell2







