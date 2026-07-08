local DynamicSoldierAni  = class("DynamicSoldierAni",function ()
    return CCLoadSprite:createSprite()
end)
DynamicSoldierAni.__index = DynamicSoldierAni
--type（兵种类型）, initPos(出生点), startPos（行军开始点）, endPos（行军结束点）,scale（缩放）

local Soldier_Type = {
    [1]="a010_0",
    [2]="Knight_0",
    [3]="GreffinF_0",
    [4]="a020_0",
    [5]="a030_1",
    [6]="Zhidanbing_0",
    [7]="zhanche_0",
    [8]="Chongche_0",    
}
--起点和终点必传，涉及到方向计算
function DynamicSoldierAni:ctor(SoldierType,startPos, endPos)
    dump("hxq DynamicSoldierAni:ctor")
    self.speedUp = 1 --默认动画速度为1
    self.scale = 1 --缩放值默认为1
    self.startPos = startPos
    self.endPos = endPos 
    self.soldierType = SoldierType
    self:initSpr(SoldierType,startPos, endPos)
end

function DynamicSoldierAni:initSpr(type,startPos, endPos)    
    local picTypeName = Soldier_Type[type]
    if picTypeName == "" then
        picTypeName = "a010_0"
    end  
    local go_direction,go_flipX = utils.getSoldierDirectionByPos(startPos,endPos)
    local back_direction,back_flipX = utils.getSoldierDirectionByPos(endPos,startPos)
    self.go_flipX = go_flipX
    self.back_flipX = back_flipX    
    self._attack_name = table.concat({picTypeName,"_",go_direction, "_attack_"})
    self._move_name = table.concat({picTypeName,"_",go_direction, "_move_"})    
    self._die_name = table.concat({picTypeName,"_",go_direction, "_die_"})

    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(self._move_name.."0.png")
    if sf then
        self:setSpriteFrame(sf)
    else
        dump(self._move_name.."0.png","warring!! DynamicSoldierAni:create no such sprite: ")
    end
    self:setFlipX(self.go_flipX)
    return true
end

--出生点（非战斗起点）
function DynamicSoldierAni:setInitPos(initPos)
    self.initPos = initPos
end
-------------------------------对外调用接口，动画组合不够可继续添加-----------------------------
--前去进攻并且死亡
function DynamicSoldierAni:goToBattleAndDie(damage,completeFunc)
    self:setPosition(self.startPos)
    local flipXFunc = self:createAniByName("flipXFunc",self.go_flipX)
    local move = self:createAniByName("move",self.endPos)
    local delay = self:createAniByName("delay",0.5)
    local battle = self:createAniByName("attack")    
    local hurtFunc = self:createAniByName("hurtFunc","-"..damage)
    local battle2 = self:createAniByName("attack") 
    local die = self:createAniByName("die")
    if completeFunc then
        self:runBehaviorTreeWithSequence(flipXFunc,move,delay,battle,hurtFunc,die,completeFunc)
    else
        self:runBehaviorTreeWithSequence(flipXFunc,move,delay,battle,hurtFunc,die)
    end
end
--对外调用接口，前去进攻并且胜利返回
function DynamicSoldierAni:goToBattleAndWin( completeFunc)
    self:setPosition(self.startPos)
    local flipXFunc1 = self:createAniByName("flipXFunc",self.go_flipX)
    local move = self:createAniByName("move",self.endPos)
    local battle = self:createAniByName("attack")
    if completeFunc then
        self:runBehaviorTreeWithSequence(flipXFunc1,move,battle,completeFunc)
    else
        self:runBehaviorTreeWithSequence(flipXFunc1,move,battle)
    end
end

--targetPos:目标点
function DynamicSoldierAni:showMoveAction(targetPos)
    local ani = self:createAniByName("move",targetPos)
    self:runBehaviorTree(ani)
end
--播放攻击动画
function DynamicSoldierAni:showBattleAction(func)
    local ani = self:createAniByName("attack")
    self:runBehaviorTree(ani)
end
--播放死亡动画
function DynamicSoldierAni:shwoDieAction( )
    local ani = self:createAniByName("die")
    self:runBehaviorTree(ani)
end
--释放
function DynamicSoldierAni:removeSoldier()
    self:removeFromParent()
end

--设置士兵模型缩放
function DynamicSoldierAni:setModelScale(scale)
    self.scale = scale
    self:setScale(scale)
end

--设置动画播放速度
function DynamicSoldierAni:setAniSpeed(speed)
    self.speedUp = speed
end

--添加玩家姓名信息
function DynamicSoldierAni:createPlayerName(name,color,sprBGName,anchorPoint)
    local PlaeyrNamePos = {
        [1] = {ccp(75,110),ccp(90,110)},
        [2] = {ccp(130,140),ccp(60,140)},
        [3] = {ccp(180,200),ccp(150,200)},
        [4] = {ccp(120,150),ccp(80,150)},
        [5] = {ccp(60,80),ccp(40,80)},
        [6] = {ccp(60,100),ccp(60,100)},
        [7] = {ccp(160,160),ccp(70,160)},
        [8] = {ccp(160,160),ccp(70,160)}
    }
    
    if color == nil then
        color = cc.c3b(255, 255, 255)
    end
    if sprBGName == nil then
        sprBGName = "frame_02png.png"
    end
    local ii = self:isFlippedX() and 1 or 2
    local position = PlaeyrNamePos[self.soldierType][ii]    
    if position == nil then
        local modelSize = self:getContentSize()
        position = ccp(modelSize.width/2, modelSize.height/2 + 40)
    end
    if anchorPoint == nil then
        anchorPoint = ccp(0.5,0.5)
    end
    
    self:removeChildByName("playerNameNode")
    local node = cc.Node:create()
    node:setName("playerNameNode")   
    node:setPosition(position)
    local adjustScale = 1/self.scale
    node:setScale(adjustScale)
    self:addChild(node)
    local bg_spr = CCLoadSprite:call("createSprite",sprBGName)
    bg_spr:setScaleX(0.8)
    bg_spr:setScaleY(0.9)
    bg_spr:setAnchorPoint(anchorPoint)
    local _x = self:isFlippedX() and 20 or -20
    bg_spr:setPosition(ccp(_x,0))
    node:addChild(bg_spr)
    
    local label = cc.Label:createWithSystemFont(name, "Helvetica", 16, cc.size(0.0,0))   
    label:setColor(color)  
    label:setAnchorPoint(anchorPoint)           
    node:addChild(label)
end

-------------------------------对外调用接口------------------------------------------


------------------------------------士兵动画行为树------------------------------------
--执行动作行为树
function DynamicSoldierAni:runBehaviorTreeWithSequence(...)
    local anis = {...}
    if table.isNilOrEmpty(anis) then
        return
    end
    --check if error
    for k,v in pairs(anis) do
        if not v then
            return
        end
    end
    local seq = cc.Sequence:create(...)
    local speed = cc.Speed:create(seq,self.speedUp)
    self:runAction(speed)
end

--创建行为单位入口
function DynamicSoldierAni:createAniByName(aniName,param2)
    --动作行为树基本单位,动作类返回动作和时间
    local BehaviorTreeNode = {
        --奔跑
        move = function ( targetPos )
            return self:createMoveAni( targetPos )
        end,
        --攻击
        attack = function (...)
            return self:createAttackAni(...)
        end,
        --死亡
        die = function (...)
            return self:createDieAni(...)
        end,
        --水平翻转
        flipXFunc = function(param2)
            local func = cc.CallFunc:create(
                function ()
                    self:setFlipX(param2)
                end
            )
            return func           
        end,
        --掉血
        hurtFunc = function (param2)
            local func = cc.CallFunc:create(
                function ()
                    self:createHurtAni(param2)
                end
            )
            return func              
        end,
        delay = function(param2)
            if type(param2) == "number" then
                return cc.DelayTime:create(param2)
            end
        end,
        --TODO      
    }
    if BehaviorTreeNode[aniName] then
        return BehaviorTreeNode[aniName](param2)
    end
end

function DynamicSoldierAni:createMoveAni( targetPos )    
    local move_frameTbl = {}
    for i=0,7 do
        local sprName = self._move_name..i..".png"
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        if sf then
            move_frameTbl[#move_frameTbl+1] = sf
        else
            break
        end
    end
    local repearTime = 3
    if #move_frameTbl <= 6 then
        repearTime = 6
    end
    local moveAnimation = cc.Animation:createWithSpriteFrames(move_frameTbl, 0.1)
    local frameAnimate = cc.Animate:create(moveAnimation)
    local frameRepeat = cc.Repeat:create(frameAnimate,repearTime)
    local moveTime = repearTime*#move_frameTbl*0.1
    local move_to = cc.MoveTo:create(moveTime,targetPos)
    local spwan = cc.Spawn:create(frameRepeat, move_to)    
    return spwan
end

function DynamicSoldierAni:createDieAni( )
    local attack_frameTbl = {}
    for i=0,6  do
        local sprName = self._die_name..i..".png"
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        if sf then
            attack_frameTbl[#attack_frameTbl+1] = sf
        else
            break
        end
    end
    local repea_time = 1    
    local attackAnimation = cc.Animation:createWithSpriteFrames(attack_frameTbl, 0.1)
    local frameAnimate = cc.Animate:create(attackAnimation)    
    local frameRepeat = cc.Repeat:create(frameAnimate,repea_time)
    return frameRepeat
end

function DynamicSoldierAni:createAttackAni( )
    local attack_frameTbl = {}
    for i=0,11  do
        local sprName = self._attack_name..i..".png"
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        if sf then
            attack_frameTbl[#attack_frameTbl+1] = sf
        else
            break
        end
    end
    local repea_time = 2
    if #attack_frameTbl <=6 then
        repea_time = 3
    end

    local attackAnimation = cc.Animation:createWithSpriteFrames(attack_frameTbl, 0.1)
    local frameAnimate = cc.Animate:create(attackAnimation)    
    local frameRepeat = cc.Repeat:create(frameAnimate,repea_time)
    return frameRepeat
end

function DynamicSoldierAni:createHurtAni(param2)
    self:removeChildByTag(58)  
    local label = cc.LabelBMFont:create(param2, "Arial_Bold_Border.fnt")
    if label ~= nil then
        label:setTag(58)
        label:setColor(cc.c3b(255, 20, 20))
        local modelSize = self:getContentSize()
        local position = ccp(modelSize.width/2, modelSize.height/2)
        label:setPosition(position)
        local adjustScale = 1/self.scale
        label:setScale(adjustScale) --缩放值调整
  
        self:addChild(label)
        local move_to = cc.MoveTo:create(0.75,ccp(position.x, position.y+60))
        local fade_out = cc.FadeOut:create(0.55)
        local scale1 = cc.ScaleTo:create(0.45,adjustScale*1.5)
        local scale2 = cc.ScaleTo:create(0.35,adjustScale)
        local spawn =  cc.Spawn:create(move_to,scale1)
        label:runAction(cc.Sequence:create(spawn,scale2,fade_out))
    end    
end

return DynamicSoldierAni