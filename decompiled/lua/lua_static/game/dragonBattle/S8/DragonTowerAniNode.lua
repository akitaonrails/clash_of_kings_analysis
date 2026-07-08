-- 巨龙s8 龙塔攻击特效，水晶矿、军械库、训练场动画
-- 世界杯s4 相关建筑动画
local DragonTowerAniNode = class("DragonTowerAniNode", cc.Node)

local aniNameConfig = {"fashe", "fire_ball", "mingzhong"}
local config = {
    [0] = {posY={190, 210, 820}, scaleY={-1,-1,1}, isLoop={false, true, false}},
    [1] = {posY={190, 190, -700}, scaleY={1,1,1}, isLoop={false, true, false}}
}

function DragonTowerAniNode:create(param)
    local node = DragonTowerAniNode.new()
    node:initView(param)  
end

function DragonTowerAniNode:initView(param)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    self.dbs8Ctrl:getDragonTowerConfig()
    self.param = param
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
    
    if self.param.parent then
        self.param.parent:removeAllChildren()
        self.param.parent:addChild(self)
    end

    self:setAniBubble()
    self:addBlessingTowerAni()
end

function DragonTowerAniNode:setAniBubble()
    if (atoi(self.param.cityType) == WorldCityType.Crystal
    or atoi(self.param.cityType) == WorldCityType.Armory
    or atoi(self.param.cityType) == WorldCityType.TrainingField
    or atoi(self.param.cityType) == WorldCityType.world_cup_crystal
    or atoi(self.param.cityType) == WorldCityType.world_cup_armory
    or atoi(self.param.cityType) == WorldCityType.world_cup_training_field)
    and atoi(self.param.hasNpc) == 1 then
        self:removeAllChildren()
        local aniNode = cc.Node:create()
        local fSprBg = CCLoadSprite:call('createScale9Sprite', "bnt_02.png");
        fSprBg:setPreferredSize(CCSizeMake(100, 100))
        aniNode:addChild(fSprBg)
        local fSpr =CCLoadSprite:call('createSprite', 'DBSE_monster_icon_1.png')
        CCCommonUtilsForLua:setSpriteMaxSize(fSpr, 65, true)
        aniNode:addChild(fSpr)
        aniNode:setPositionY(220)
        self:addChild(aniNode)
        local moveBy = cc.MoveBy:create(1, ccp(0, 15))
        local moveRBy = cc.MoveBy:create(1, ccp(0, -15))
        local forever = cc.RepeatForever:create(cc.Sequence:create(moveBy, moveRBy))
        aniNode:runAction(forever)
    end
end

function DragonTowerAniNode:updateView(dict)
    local tbl = dictToLuaTable(dict)
    if atoi(self.param.cityType) == WorldCityType.DragonTower
    or atoi(self.param.cityType) == WorldCityType.world_cup_dragon_tower then
        if tbl.pointId and atoi(tbl.pointId) == atoi(self.param.index) then
            local direction = 0
            if self.dbs8Ctrl.m_dragonTowerConfig[atoi(self.param.index)] then
                direction = self.dbs8Ctrl.m_dragonTowerConfig[atoi(self.param.index)]
            end
            local delatTime1 = cc.DelayTime:create(0.5)
            local delatTime2 = cc.DelayTime:create(1.5)
            local delatTime3 = cc.DelayTime:create(0.2)
            local function laFunc1() -- 发射
                self:setAttaceAni(direction, 1)
            end
            local function laFunc2() -- 火球运动
                local aniNode = self:setAttaceAni(direction, 2)
                if aniNode then
                    local function aniEnd()
                        aniNode:setVisible(false)
                    end
                    aniNode:stopAllActions()
                    aniNode:setVisible(true)
                    aniNode:setPosition(ccp(0, config[direction].posY[2]))
                    local mov = cc.MoveTo:create(1.5, ccp(0, config[direction].posY[3]))
                    local fun = cc.CallFunc:create(aniEnd)
                    aniNode:runAction(cc.Sequence:create(mov, fun))
                end
            end
            local function laFunc3() -- 命中
                self:setAttaceAni(direction, 3)
            end

            local function laFunc4() -- 显示伤害
                if atoi(tbl.count) > 0 then
                    local addLabel = cc.Label:createWithSystemFont("-" .. tbl.count, "Helvetica", 22, cc.size(0.0,0))
                    if (addLabel ~= nil) then
                        addLabel:setColor(cc.c3b(255, 20, 20))
                        self:addChild(addLabel)
                        addLabel:setPositionY(config[direction].posY[3])
                        addLabel:setOpacity(0)
                        local delatTime1 = cc.DelayTime:create(0)
                        local act1 = cc.MoveBy:create(1, ccp(0, 30))
                        local function laFunc1()
                            addLabel:setOpacity(255)
                        end
                        local function laFunc2()
                            addLabel:removeFromParent()
                        end
                        local funcall1= cc.CallFunc:create(laFunc1)
                        local funcall2= cc.CallFunc:create(laFunc2)
                        addLabel:setScale(2)
                        addLabel:runAction(cc.Sequence:create(delatTime1,funcall1,act1,funcall2))
                    end
                end
            end
            local funcall1= cc.CallFunc:create(laFunc1)
            local funcall2= cc.CallFunc:create(laFunc2)
            local funcall3= cc.CallFunc:create(laFunc3)
            local funcall4= cc.CallFunc:create(laFunc4)
            local seq = cc.Sequence:create(funcall1, delatTime1, funcall2, delatTime2, funcall3, delatTime3, funcall4)
            self:stopAllActions()
            self:runAction(seq)
        
        end
    end
end

function DragonTowerAniNode:setAttaceAni(direction, index)
    local aniName = aniNameConfig[index]
    local scaleY = config[direction].scaleY[index]
    local posY = config[direction].posY[index]
    local tagIndex = index
    local isLoop = config[direction].isLoop[index]
   
    local animationObj = self:getChildByTag(atoi(self.param.index)+tagIndex)
    if animationObj then
        animationObj:setAnimation(0, aniName, isLoop)
    else
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local json = rootPath .. "s8_dragon_tower.json"
        local atlas = rootPath .. "sk_s8_dragon_tower.atlas"
        if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
            animationObj = IFSkeletonAnimation:call("create", json, atlas)
            if animationObj then
                animationObj:setTag(atoi(self.param.index)+tagIndex)
                animationObj:setToSetupPose()
                animationObj:setAnimation(0, aniName, isLoop)
                self:addChild(animationObj)
                animationObj:setScaleY(scaleY)
                animationObj:setPosition(ccp(0,posY))
            end
        end
    end
    return animationObj
end

function DragonTowerAniNode:addBlessingTowerAni()
    if atoi(self.param.cityType) == WorldCityType.world_cup_blessing_tower then
        local aniNode = self:getChildByTag(atoi(self.param.index))
        if atoi(self.param.isChooseBuff) == 1 then
            if aniNode then
                aniNode:setVisible(true)
            else
                aniNode = cc.Node:create()
                aniNode:setTag(atoi(self.param.index))
                self:addChild(aniNode)

                local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
                local json = rootPath .. "skinparticle/AngelArmyTraining.json"
                local atlas = rootPath .. "sk_AngelArmyTraining_face.atlas"
                if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
                    local animationObj = IFSkeletonAnimation:call("create", json, atlas)
                    if animationObj then
                        animationObj:setAnimation(0, "animation", true)
                        aniNode:addChild(animationObj)
                        animationObj:setScale(0.5)
                        animationObj:setPosition(ccp(0, 0))
                    end
                end
            end
        else
            if aniNode then
                aniNode:setVisible(false)
            end
        end

    end
end

function DragonTowerAniNode:onEnter()
    registerScriptObserver(self, self.updateView, "MsgDragonTowerAniNode")
end

function DragonTowerAniNode:onExit()
    unregisterScriptObserver(self, "MsgDragonTowerAniNode")
end

return DragonTowerAniNode