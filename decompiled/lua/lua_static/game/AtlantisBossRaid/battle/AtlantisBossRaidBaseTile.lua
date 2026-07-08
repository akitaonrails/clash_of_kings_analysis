

local AtlantisBossRaidBaseTile = class("AtlantisBossRaidBaseTile", cc.Layer)

local  nodeZOrder = 
{    
    infoOrder = 20,
    djSpine = 10,
    otherSpine = 8,
    debug = 0,
}
local R = tostring

function AtlantisBossRaidBaseTile:setDeathCallback(onDeathCallback)
    self.onDeathCallback = onDeathCallback
end
function AtlantisBossRaidBaseTile:deleteCurseTime()
   
end 
function AtlantisBossRaidBaseTile:addCurseTime(endTime)
end 

function AtlantisBossRaidBaseTile:addHurtNode(subHp,crit)
     
  --  local node  =  cc.Node:create()
     
    local str = ""

    local isCrit = crit and crit > 1

    if isCrit then 
        str  = "-".. math.ceil(tonumber(subHp)/crit)  .."x".. crit
    else 
        str  = "-"..math.ceil(tonumber(subHp))
    end 
    local label = Drequire("game.components.SimpleBitmapLabel").new()
    label:setFontPrefix("att_")
    label:setSpace(-10)
    label:setString( str )
    label:setAnchorPoint(ccp(0.5, 0) )
    label:setPositionY(200)
    label:setCascadeOpacityEnabled(true)
    self:addChild(label,9999)

    -- if  isCrit then 
    --     str1 =  "+"..crit
    --     local labelCrit = Drequire("game.components.SimpleBitmapLabel").new()
    --     labelCrit:setFontPrefix("att_")
    --     labelCrit:setSpace(-10)
    --     labelCrit:setString( str1 )
    --     labelCrit:setAnchorPoint(ccp(0, 0) )
    --     labelCrit:setPositionX(10) 
    --     local  width = label:getContentSize().width

    --     -- label:setPositionX(-label:getContentSize().width/2)
    --     -- labelCrit:setPositionX(label:getContentSize().width/2)
    --     labelCrit:setScale(1.5) 
    --     labelCrit:setCascadeOpacityEnabled(true)
    --     node:addChild(labelCrit)
    --  end 

    local dt = 2
    local moveBy = cc.MoveTo:create(dt, ccp(0, 400))
    local fade_out = cc.FadeTo:create(dt, 0)
    local spawn =  cc.Spawn:create(fade_out, moveBy)
    local fadeAction = cc.Sequence:create(spawn, cc.CallFunc:create(function()
        label:removeFromParent()
    end))
    label:runAction(fadeAction)
    
   -- self:addChild(node)
end 


function AtlantisBossRaidBaseTile:deathSpinePlay(callBack)
    local atlasfile = ""
    local jsonfile = ""
   -- local actionName = 

    if self.data.type == R(RaidMapTileType.MONSTER) then 
        atlasfile = "sk_kongluo_xgsw_face.atlas"
        jsonfile = "sk_kongluo_xgsw_face.json"
    elseif self.data.type == R(RaidMapTileType.MONSTER_BIG) then 

        atlasfile = "sk_kongluo_shsw_face.atlas"
        jsonfile = "sk_kongluo_shsw_face.json"
    end 

    local beAttackSelfEffect = utils.createSpineAnimation(atlasfile, jsonfile)
    ----dump(_animationObj)
    if beAttackSelfEffect then
        self:addChild(beAttackSelfEffect,nodeZOrder.infoOrder)
        beAttackSelfEffect:setAnimation(0, "animation", true)

        local animTime = beAttackSelfEffect:call("getAnimationDuration", "animation")
        
        self.spine:stopAllActions()
        local delay = cc.DelayTime:create(0.33)
        animTime = animTime/2
        local fade_out = cc.FadeOut:create(animTime)
        local callfunc = cc.CallFunc:create(function()

             if callBack then  
                callBack()
             end 
          
        end)
        local sequence = cc.Sequence:create(fade_out,callfunc)
        self.spine:runAction(sequence)
    else 

        if callBack then  
            callBack()
         end 
    end  
end 

function AtlantisBossRaidBaseTile:beAttack(subHp, nowHp,crit) --这里掉血需要加字段 
    --没有死亡，播放攻击血量动画
    
    local cirt1 = math.floor(tonumber(crit or 100)/100)
    self:addHurtNode(subHp,cirt1) 
  --  self:addHurtNode(subHp,tonumber("2")) 
    self:setHp(nowHp)
    self.spine:setCascadeOpacityEnabled(true)
    --此处处理死亡动画
    if self.data.hp <= 0 then 
        self:deathSpinePlay(function() 
            if self.onDeathCallback then 
                self.onDeathCallback(self.data.x, self.data.y)
            end
        end)
    end
end

function AtlantisBossRaidBaseTile:setHp(hp)
    self.data.hp = tonumber(hp)
    --刷新ui
    if self.hpBar == nil then return end
    self.hpBar:setHp(self.data.hp)
end

function AtlantisBossRaidBaseTile:initWithSid(map, data, showHp, playBirthAnim)
    self.data = data
    self.skinsArr = {}
    self.m_isAction = false
    if showHp then 
        self:createHp()
    end

    local ctl = require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance()
    self.masterData = RaidSystem.getInstance().RaidMonsterConfig:getConfigById(data.monsterId)
    local config = self.masterData
    self.res_type = config.res_type
    if config.res_type == "1" then 
        local Utils = Drequire('game.formationTrain.utils.Utils')
        local smallpackname = config.smallpackname
        local skinname = config.skinname
        local actname = 'dj'
        local atlasname = config.atlasname
        if not DynamicResourceController2:call("checkDynamicResource", smallpackname) then
            DynamicResourceController2:call("bringFront", smallpackname)
            -- 默认形象
        end
        self.spine = Utils.createSpine( skinname,actname,atlasname )
        self.spine:setScale(tonumber(config.zoom))
        local points = string.split(config.effect_offset, ";")
        if data.occupyNum == "9" then 
            self.spine:setPosition(ccp( tonumber(points[1]), tonumber(points[2])+map.tileHeight*1.5))

            map.mapSecPoints[tonumber(data.x).."_"..tonumber(data.y-1)] = data
            map.mapSecPoints[tonumber(data.x).."_"..tonumber(data.y-2)] = data
            map.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y)] = data
            map.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y-1)] = data
            map.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y-2)] = data
            map.mapSecPoints[tonumber(data.x-2).."_"..tonumber(data.y)] = data
            map.mapSecPoints[tonumber(data.x-2).."_"..tonumber(data.y-1)] = data
            map.mapSecPoints[tonumber(data.x-2).."_"..tonumber(data.y-2)] = data
        elseif data.occupyNum == "4" then 
            self.spine:setPosition( ccp( tonumber(pos[1]) , tonumber(pos[2]) ) )
            map.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y-1)] = data
            map.mapSecPoints[tonumber(data.x).."_"..tonumber(data.y-1)] = data
            map.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y)] = data
        else
            self.spine:setPosition(ccp( tonumber(points[1]), tonumber(points[2])))
        end
        self:addChild( self.spine,nodeZOrder.djSpine)
    else 
        local smallpackname = config.smallpackname
        if not DynamicResourceController2:call("checkDynamicResource", smallpackname) then
            DynamicResourceController2:call("bringFront", smallpackname)
        end

        ----dump( skinconfig )
         local idle  = self:getAcitonByName("skinconfig_daiji")

        if next(idle) == nil then return  end 
        self.spine = Drequire("game.avatar.AvatarFaceShowView").new(idle.animName)
        self.spine:setScale(tonumber(config.zoom))
        local points = string.split(config.effect_offset, ";")
        if data.occupyNum == "9" then 
            self.spine:setPosition(ccp( tonumber(points[1]), tonumber(points[2])+map.tileHeight*1.5))
        elseif data.occupyNum == "4" then 
          --  self.spine:setPosition(ccp( tonumber(points[1]), tonumber(-128)+map.tileHeight*0.5))
            self.spine:setPosition(ccp( tonumber(points[1]), tonumber(points[2])+map.tileHeight*0.5))
        else
            self.spine:setPosition(ccp( tonumber(points[1]), tonumber(points[2])))
        end
        self:addChild( self.spine, nodeZOrder.djSpine )
        self.spine:setVisible(false)

    end


    if CCCommonUtilsForLua:isFunOpenByKey("AtlantisBossRaid_debug") then 
        
        self.touchEffect = CCLoadSprite:createSprite("world_tile_white.png");
        self.touchEffect:setOpacity(128)
        self:addChild( self.touchEffect,nodeZOrder.debug )

        if data.occupyNum == "9" then 
            self.touchEffect:setScale(3)
            local size =  self.touchEffect:getContentSize()
            self.touchEffect:setPositionY(size.height/2+64)
        elseif   data.occupyNum == "4" then 
            self.touchEffect:setScale(2)
            local size =  self.touchEffect:getContentSize()
            self.touchEffect:setPositionY(size.height/2)
        end 
      
    end
    
    --创建 怪物名称
    -- self.nameBg = CCLoadSprite:createSprite("bg_wenzi_bg.png")
    -- self.nameBg:setPositionY(20)
    -- self:addChild( self.nameBg,nodeZOrder.infoOrder)
    local nameStr = getLang(config.name)
    if CCCommonUtilsForLua:isFunOpenByKey("AtlantisBossRaid_debug") then 
        nameStr = nameStr.."("..data.x..","..data.y..")"
    end
    self.numLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 32, cc.size(0.0,0))
    self.numLabel:setColor(cc.c3b(255, 0, 0))
    self.numLabel:setPositionY(-50)
    self.numLabel:setAnchorPoint(0.5, 0.5)
    self:addChild(self.numLabel,nodeZOrder.infoOrder)
    
    

    local jionAnim  = self:getAcitonByName("skillconfig2")
    
    if playBirthAnim and next(jionAnim) ~= nil then 
        self:palyActionByResType2(jionAnim.animName,jionAnim.animTime,function()   
            self.spine:setVisible(true)
        end)
        return 
    else 
        self.spine:setVisible(true)
    end 
    --播放出生动画 --这里
    -- if playBirthAnim then 
    --     self.spine:setVisible(false)
    --     self.nameBg:setVisible(false)
    --     self.hpBar:setVisible(false)

    --     local atlasfile = "artillery_9022101.atlas"
    --     local jsonfile = "artillery_9022101.json"
    --     local beAttackSelfEffect = utils.createSpineAnimation(atlasfile, jsonfile)
    --     if beAttackSelfEffect then
    --         self:addChild(beAttackSelfEffect)
    --         beAttackSelfEffect:setAnimation(0, "animation", false)

    --         local animTime = beAttackSelfEffect:call("getAnimationDuration", "animation")
    --         self:stopAllActions()
    --         self:runAction(utils.getDelayAction(animTime, function (  )
    --             self.spine:setVisible(true)
    --             self.nameBg:setVisible(true)
    --             self.hpBar:setVisible(true)
    --         end))
    --     end
    -- end
end
function AtlantisBossRaidBaseTile:setEnemyName()
    self.numLabel:setColor(cc.c3b(0, 255, 0))
end 
function AtlantisBossRaidBaseTile:udpateEnemyName()
    local nameStr = getLang(self.masterData.name)
    if CCCommonUtilsForLua:isFunOpenByKey("AtlantisBossRaid_debug") then 
        nameStr = nameStr.."("..self.data.x..","..self.data.y..")"
    end
    self.numLabel:setString(nameStr)


    if CCCommonUtilsForLua:isFunOpenByKey("AtlantisBossRaid_debug") then 
        self.touchEffect:removeFromParentAndCleanup()
        self.touchEffect = CCLoadSprite:createSprite("world_tile_white.png");
        self.touchEffect:setOpacity(128)
        self:addChild( self.touchEffect,nodeZOrder.debug )

        if self.data.occupyNum == "9" then 
            self.touchEffect:setScale(3)
            local size =  self.touchEffect:getContentSize()
            self.touchEffect:setPositionY(size.height/2+64)
        elseif   self.data.occupyNum == "4" then 
            self.touchEffect:setScale(2)
            local size =  self.touchEffect:getContentSize()
            self.touchEffect:setPositionY(size.height/2)
        end 
      
    end
end 
function AtlantisBossRaidBaseTile:getAcitonByName(name)

    if  self.skinsArr[name] then 
        
        return self.skinsArr[name]
    end 
    
    self.skinsArr[name] = {}

    local actioninfo = self.masterData[name]
     
     if  actioninfo and actioninfo ~= "" then 
        local skins = string.split(actioninfo, ":")
        self.skinsArr[name].animName = skins[1]
        self.skinsArr[name].animTime = tonumber(skins[2]) 
     end 
  
    return  self.skinsArr[name] 
end 
function AtlantisBossRaidBaseTile:createHp()
    if self.hpBar ~= nil then return end
    self.hpBar = Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidProgressRed"):create(self.data.hp, self.data.maxHp)
    local size = self.hpBar:getContentSize()
    self.hpBar:setPositionX(-77.5)
    self.hpBar:setPositionY(-25)
    self:addChild(self.hpBar,nodeZOrder.infoOrder)
end

--显示攻击动画
function AtlantisBossRaidBaseTile:playAttackAnim()

    if self.m_isAction then 
        return 
    end 
    self.m_isAction = true
    local atkAnim = self:getAcitonByName("skinconfig_gongji")
    if next(atkAnim) == nil then return end
    self.spine:setVisible(false)
    local anim = Drequire("game.avatar.AvatarFaceShowView").new(atkAnim.animName)
    
    --这里需要特殊处理  
    anim:setScale( self.spine:getScaleX() )
    anim:setPosition( self.spine:getPosition() )
    self:addChild( anim, nodeZOrder.otherSpine)
    local time = anim:getAcitonTime() == 0 and atkAnim.animTime or anim:getAcitonTime()
    self:runAction(utils.getDelayAction(time, function (  )
        self.spine:setVisible(true)
        self.m_isAction = false
        anim:removeFromParent()
    end))
end

--显示护罩
function AtlantisBossRaidBaseTile:showShield(spineName)
    if self.shieldEffect then return end
    -- local atlasfile = "sk_ytlds_shhd_face.atlas"
    -- local jsonfile = "sk_ytlds_shhd_face.json"

    local atlasfile = "sk_kongluo_shhd_face.atlas"
    local jsonfile = "sk_kongluo_shhd_face.json"
     
     if spineName then 
        atlasfile =  spineName .. ".atlas"
        jsonfile = spineName .. ".json"
     end 

    self.shieldEffect = utils.createSpineAnimation(atlasfile, jsonfile)
    if self.shieldEffect then
        self.shieldEffect:setPosition( self.spine:getPosition() )
        self:addChild(self.shieldEffect)
        self.shieldEffect:setAnimation(0, "idle", true)
    end
end

function AtlantisBossRaidBaseTile:hideShield()
    if self.shieldEffect then 
        self.shieldEffect:setAnimation(0, "posui", false)
        local animTime = self.shieldEffect:call("getAnimationDuration", "posui")
        self.shieldEffect:stopAllActions()
        self.shieldEffect:runAction(utils.getDelayAction(animTime, function (  )
            self.shieldEffect:removeFromParent()
            self.shieldEffect = nil
        end))
    end
end


--从地图移除自己 如果有消失动画则播放后移除，如果没有直接删除
--这里只有res_type == 2的时候专用 如果有资源类型1的时候请修改
function AtlantisBossRaidBaseTile:playeActionEndCallBack(reCallBack,name,isVisible) 
  
    

  if not name then  
    if reCallBack then 
        reCallBack()
    end  
    return 
  end 

  local anim =  self:getAcitonByName(name)

  if next(anim) == nil then 
    if reCallBack then 
        reCallBack()
    end  
    return 
  end 
   
  

  if  self.res_type == "2" then 
    self:palyActionByResType2(anim.animName,anim.animTime,reCallBack,isVisible)
  elseif self.res_type == "1" then 
    self:palyActionByResType1(anim.animName,anim.animTime,reCallBack,isVisible)
  end 
  
   
end 


function AtlantisBossRaidBaseTile:palyActionByResType1(animName,animTime,callback,isVisible)
     
    self.m_isAction  = false
    if  callback then callback() end 
end  
--针对于资源类型二的播放动画处理
function AtlantisBossRaidBaseTile:palyActionByResType2(animName,animTime,callback,isVisible)
   
      
    if animName == nil or animTime == nil then 
         if callback then callback() end 
        return 
    end
    self.m_isAction  = true 

    self.spine:setVisible(false)
    local anim = Drequire("game.avatar.AvatarFaceShowView").new(animName)

    anim:setScale( self.spine:getScaleX() )
    anim:setPosition( self.spine:getPosition() )
    self:addChild(anim, nodeZOrder.otherSpine)
    local time = anim:getAcitonTime() == 0 and animTime or anim:getAcitonTime()
    Dprint("action = "..animName.."time = "..time)
    self:runAction(utils.getDelayAction(time,function ()

        if isVisible == nil then  --默认显示
            self.spine:setVisible(true) 
        else 
            self.spine:setVisible(isVisible)
        end 
        
        self.spine:rePlayAciton()
        anim:removeFromParent()
        self.m_isAction  = false
        if callback then callback() end 
    end))
end

return AtlantisBossRaidBaseTile