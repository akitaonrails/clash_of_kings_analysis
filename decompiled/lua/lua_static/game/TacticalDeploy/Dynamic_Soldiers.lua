--创建在阵法中显示的动态士兵
local SoldierSpr  = class("SoldierSpr",function ()
    return CCLoadSprite:createSprite()
end)
SoldierSpr.__index = SoldierSpr

local Soldier_Type = {
    [1]="a010_0",
    [2]="Knight_0",
    [3]="GreffinF_0",
    [4]="a020_0",
    [5]="a060_0",
    [6]="Zhidanbing_0",
    [7]="zhanche_0",
    [8]="Chongche_0",    
}

function SoldierSpr:create(SoldierType)
    local spr = SoldierSpr.new()
    if spr:initSpr(SoldierType,x,y) then
        return spr
    end
end

function SoldierSpr:initSpr(type)    
    local picTypeName = Soldier_Type[type]
    if picTypeName == "" then
        picTypeName = "a010_0"
    end
    self.attack_name = picTypeName.."_NW_attack_"
    self.move_name = picTypeName.."_NW_move_"
    self.daiji_name = picTypeName.."_N_daiji_"
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(self.move_name.."0.png")
    if sf then
        self:setSpriteFrame(sf)
    else
        dump(self.move_name.."0.png","warring!! SoldierSpr:create no such sprite: ")
    end
    self:setFlipX(true)
    self.position = nil
    self:removeAllChildren()
    --创建button
    self.menuItem = cc.ControlButton:create()
	self.menuItem:setPreferredSize(cc.size(50,50))
	self.menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"), CCControlStateNormal)
    self.menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"), CCControlStateHighlighted)
    self.menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"), CCControlStateDisabled)
    self.menuItem:setAnchorPoint(ccp(0,0))
    self.menuItem:setPosition(ccp(50,50))
	self:addChild(self.menuItem)
	self.menuItem:addHandleOfControlEvent(function(eventName, sender) self:showBattleAction() end, CCControlEventTouchUpInside)
    return true
end

--播放奔跑动画
function SoldierSpr:showMoveAction()
    local move_frameTbl = {}
    for i=0,7 do
        local sprName = self.move_name..i..".png"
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
    local moveAnimation = cc.Animation:createWithSpriteFrames(move_frameTbl, 0.07)
    local frameAnimate = cc.Animate:create(moveAnimation)    
    local frameRepeat = cc.Repeat:create(frameAnimate,repearTime)
    local seq = cc.Sequence:create(frameRepeat)
    self:runAction(seq)
end

--播放攻击动画
function SoldierSpr:showBattleAction()
    local attack_frameTbl = {}
    for i=0,11  do
        local sprName = self.attack_name..i..".png"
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

    local attackAnimation = cc.Animation:createWithSpriteFrames(attack_frameTbl, 0.07)
    local frameAnimate = cc.Animate:create(attackAnimation)    
    local frameRepeat = cc.Repeat:create(frameAnimate,repea_time)
    local func = cc.CallFunc:create(
            function()           
                local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(self.daiji_name.."0.png")                
                if sf then
                    self:setSpriteFrame(sf)
                else
                    sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(self.attack_name.."0.png") --备用
                    if sf then
                        self:setSpriteFrame(sf)
                    end
                end
            end
        )
    local seq = cc.Sequence:create(frameRepeat,func)
    self:runAction(seq)
end

function SoldierSpr:setEndPos(pos)
    self.position = pos
end

function SoldierSpr:fadeOutOnMap()
    self:removeFromParent()
    --取消缩进动画
    -- local fade_out = cc.FadeOut:create(0.7)
    -- local scale_to = cc.ScaleTo:create(0.5,0,0)
    -- local move_by = cc.MoveTo:create(0.75,ccp(270,70))
    -- local func = cc.CallFunc:create(
    --     function()
    --         self:removeFromParent()
    --     end
    -- )
    -- local spwan = cc.Spawn:create(move_by,fade_out,scale_to)
    -- local seq = cc.Sequence:create(spwan,func)
    -- self:runAction(seq)
end


return SoldierSpr