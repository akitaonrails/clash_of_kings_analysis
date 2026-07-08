

local BaseTile = class("BaseTile", cc.Layer)
local AtlantisBossRaidController = require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance()
function BaseTile:beAttack(subHp, nowHp)
    self:setHp(nowHp)
    --此处处理死亡动画
    --这里不处理死亡动画，在移动城堡的地方处理，判断如果移动城堡时候，血量《=0，则播放死亡动画，否则播放迁城动画
end

function BaseTile:update()
    if self.hpBar~= nil and self.safeCdEndTime~=nil and self.safeCdEndTime >= 0 then 
        if self.safeCdEndTime%self.oneHpTime == 0 then 
            self.hpBar:setHp( self.hpBar:getHp() + 1)
        end
        self.safeCdEndTime = self.safeCdEndTime  - 1
    else
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
        if self.hpBar ~= nil then
            self.hpBar:setHp( 5 )
        end
    end
end

function BaseTile:onEnter()
  --  gNotifierCenter:listen("MSG_VIVE_CURSE_TIME", self.viewCurseTime, self) 
end

function BaseTile:onExit()
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end
function BaseTile:onCleanup()
 
  self:deleteCurseTime()
  
end
function BaseTile:viewCurseTime(tbl)  --uid , isView

end 

function BaseTile:deleteCurseTime()

    self:closeSchedule()

    if  self.curseNode  then 
        self.curseNode:stopAllActions()
        self.curseNode:removeFromParentAndCleanup()
        self.curseNode = nil 
    end 
  
    
end 

function BaseTile:onCleanup()
    self:deleteCurseTime()
end 

function BaseTile:closeSchedule()
	-- body
    if self.m_curseEntry then
		self:getScheduler():unscheduleScriptEntry(self.m_curseEntry)
		self.m_curseEntry = nil
	end
end


function BaseTile:updateCurse(dt)
    self.endTime =  self.endTime  - 1 
    
    if  self.endTime  < 6  and self.endTime > 0   then  --先30
       
       if  self.curseNode  then 
            self.curseNode:setVisible(true)
            local numSpr = self.curseNode:getChildByTag(100)

            if numSpr then 
                numSpr:setString(self.endTime)
            end 
           
            -- self.curseNode :addChild(numSpr)
            -- self.curseNode :setVisible(false)
            -- local cb = cc.CallFunc:create(function()
            --         numSpr:stopAllActions()
            --         numSpr:removeFromParent()
            -- end)
            -- numSpr:setOpacity(0)
            -- local fadeIn   = cc.FadeIn:create(0.4)
            -- local fadeOut  = cc.FadeOut:create(0.4)
            -- local sequence = cc.Sequence:create(fadeIn,fadeOut,cb)
            -- numSpr:runAction( action )
        end
    elseif self.endTime <= 0 then
          self:deleteCurseTime() 
    end 
end 

function BaseTile:addCurseTimeNode()
    if  not self.curseNode  then 
      
        self.curseNode = cc.Node:create()
        local curseEffect = utils.createSpineAnimation("sk_kongluo_xgzz_face.atlas", "sk_kongluo_xgzz_face.json")

        if curseEffect then 
            self.curseNode:addChild(curseEffect)  
            curseEffect:setAnimation(0, "animation", true)
        end 
        
        local numSpr = cc.LabelTTF:create("", "Helvetica", 64)
        numSpr:setString(self.endTime)
        self.curseNode:addChild(numSpr)  
        numSpr:setTag(100)

        self.curseNode:setVisible(false)
        self.curseNode:setPositionY(200)
        self:addChild(self.curseNode,99)
    end 
   
end 
function BaseTile:addCurseTime(endTime) --添加计时器
    
    local sEndTiem = tonumber(endTime)/1000
    local oEndTiem = getTimeStamp()
    if (not self.m_curseEntry) and  tonumber(endTime)  > getTimeStamp() then
        self.endTime =  math.ceil(sEndTiem - oEndTiem) 
        self.m_curseEntry = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCurse(dt) end, 1, false)
        self:addCurseTimeNode()
    end
 
end
function BaseTile:udpateEnemyName()
end 
function BaseTile:setHp(hp)
    self.data.cityDefValue = tonumber(hp)
    --刷新ui
    if self.hpBar == nil then return end
    self.hpBar:setHp(self.data.cityDefValue)
    if self.data.cityDefValue >= tonumber(self.data.maxCityDefValue) then 
        self:hideShield()
    end
end

function BaseTile:deathSpinePlay(callBack)

    if callBack then 
        callBack()
    end 
end 
function BaseTile:addPlayerCommonSpine(map, data,spineId,offest) 
      -- 510135)) 
      local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", spineId, "para1")

      if not para1 then 
        return 
      end 
      
      local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", tonumber(para1))
      if not ainfo then return end
      local skinName = ainfo:call("getOutCastleConfigName")
      --dump("皮肤名称")
      local pics = arrayToLuaTable(ainfo:call("getAddPictures"))
  
      if #pics > 0 then --这是旧类型的皮肤
          local effectart = CCCommonUtilsForLua:call("getPropById", "510135", "effectart")
          --dump(effectart)
          CCLoadSprite:call("loadDynamicResourceByName", effectart)
          local avatarPic = cc.Node:create()
          for _,v in pairs(pics) do 
              -- --dump(v:call("getPic"))
              local pic = CCLoadSprite:createSprite(v:call("getPic"))
              pic:setAnchorPoint(0.5,0)
              avatarPic:addChild( pic ,10)
          end
          avatarPic:setPositionY( map.tileHeight/-2 )
          if data.occupyNum == "4" then 
              avatarPic:setPositionY(  map.tileHeight/2 )
          end
          self.spine = avatarPic
      else --这是新类型的，带动画的皮肤
          local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
          AvatarController:getInstance():adjustNodeByConfig(skinName, avatarShow)
          avatarShow:setPositionX( 0 )
          avatarShow:setPositionY( map.tileHeight/-2 )
          if data.occupyNum == "4" then 
              avatarShow:setPositionY(  map.tileHeight/2 )
          end
          self.spine = avatarShow
      end

      if  offest and offest ~= "" then --增加偏移量
         local xy = string.split(offest,";") 
         local ox = self.spine:getPositionX()
         local oy = self.spine:getPositionY()
         self.spine:setPosition(ccp(ox + tonumber(xy[1]),oy + tonumber(xy[2])))
      end 
end 
function BaseTile:addPlayerRealSpine(map, data)
    if data.citySkin==nil or data.citySkin.sid == nil then 
        CCLoadSprite:call("loadDynamicResourceByName", "world_city")
        CCLoadSprite:call("loadDynamicResourceByName", "world_city1")
        CCLoadSprite:call("loadDynamicResourceByName", "world_city2")
        local isKing = data.isKing == "1"
        local castleId = self:makeCityId(tonumber(data.level), tonumber(data.raceType), isKing)
        local addPic = CCCommonUtilsForLua:call("getPropByIdGroup", "worldcastle", tostring(castleId), "addPic")
        local picParam = splitString(addPic, ":")
        --------dump(picParam, "picParam")
        local icon = picParam[1] .. ".png"
        -- local offset = splitString(picParam[2], ":")
        local pos = splitString(picParam[2], ",")
        ------dump(castleId)
        ------dump(addPic)
        ------dump(icon)
        ------dump(pos)
        local spr = CCLoadSprite:call("createSprite", icon)
        spr:setAnchorPoint(ccp(0, 0))
        if data.occupyNum == "4" then 
            spr:setPosition( ccp( tonumber(pos[1]) , tonumber(pos[2]) ) )
            map.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y-1)] = data
            map.mapSecPoints[tonumber(data.x).."_"..tonumber(data.y-1)] = data
            map.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y)] = data
        else
            spr:setPosition( ccp( tonumber(pos[1]), tonumber(pos[2])+map.tileHeight/2 ) )
        end
        self.spineStartY = spr:getPositionY()
        self.spine = spr
        self.spine:setCascadeOpacityEnabled(true)
        -- self:addChild(spr, 10)

        -- if self.nameBg then 
        --     self.nameBg:setPositionX( self.spine:getPositionX() )
        -- end
        -- if CCCommonUtilsForLua:isFunOpenByKey("AtlantisBossRaid_debug") then 
        --     self.touchEffect = CCLoadSprite:createSprite("world_tile_white.png");
        --     self.touchEffect:setOpacity(128)
        --     self:addChild( self.touchEffect , 1)
        -- end

       
        return
    end

    -- 510135)) 
    local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", tonumber(data.citySkin.sid))
    if not ainfo then return end
    local skinName = ainfo:call("getOutCastleConfigName")
    --dump("皮肤名称")
    local pics = arrayToLuaTable(ainfo:call("getAddPictures"))

    if #pics > 0 then --这是旧类型的皮肤
        local effectart = CCCommonUtilsForLua:call("getPropById", "510135", "effectart")
        --dump(effectart)
        CCLoadSprite:call("loadDynamicResourceByName", effectart)
        local avatarPic = cc.Node:create()
        for _,v in pairs(pics) do 
            -- --dump(v:call("getPic"))
            local pic = CCLoadSprite:createSprite(v:call("getPic"))
            pic:setAnchorPoint(0.5,0)
            avatarPic:addChild( pic ,10)
        end
        avatarPic:setPositionY( map.tileHeight/-2 )
        if data.occupyNum == "4" then 
            avatarPic:setPositionY(  map.tileHeight/2 )
        end
        self.spine = avatarPic
    else --这是新类型的，带动画的皮肤
        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
        AvatarController:getInstance():adjustNodeByConfig(skinName, avatarShow)
        avatarShow:setPositionX( 0 )
        avatarShow:setPositionY( map.tileHeight/-2 )
        if data.occupyNum == "4" then 
            avatarShow:setPositionY(  map.tileHeight/2 )
        end
        self.spine = avatarShow
    end
     
end 

-- function BaseTile:addPlayerCommonSpine(map, data)  
--     local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
--     AvatarController:getInstance():adjustNodeByConfig(skinName, avatarShow)
--     avatarShow:setPositionX( 0 )
--     avatarShow:setPositionY( map.tileHeight/-2 )
--     if data.occupyNum == "4" then 
--         avatarShow:setPositionY(map.tileHeight/2)
--     end
--     self.spine = avatarShow
-- end 

function BaseTile:initWithSid(map, data, showHp)
    self.data = data
    self.endTime = 0 
    if showHp then 
        self:createHp()
    end

    --显示玩家姓名
    self:createName()
    local config =  AtlantisBossRaidController:getRaidDungeonConfig()
    -- RaidMapTileType = {
    --     FREE = 0, --空闲点0
    --     PLAYER_CITY = 1, --玩家城堡1
    --     MONSTER = 2, --小怪2
    --     BOSS = 3, --boss3
    --     BOSS_RANGE = 4, --副点4
    --     T_PLAYER_CITY = 5, --坦克玩家城堡5
    if data.type == tostring(RaidMapTileType.T_PLAYER_CITY) then
        
         if  config.player_tank_common and config.player_tank_common ~="" then 
              self:addPlayerCommonSpine(map,data,config.player_tank_common,config.player_tank_common_offest)
         else 
            self:addPlayerRealSpine(map, data) 
         end 
    elseif  data.type == tostring(RaidMapTileType.PLAYER_CITY) then 
        if  config.player_other_common  and config.player_other_common ~="" then 
            self:addPlayerCommonSpine(map, data,config.player_other_common,config.player_other_common_offest)
        else 
            self:addPlayerRealSpine(map, data) 
        end 
    end 
    
    
    if not self.spine then 
        self:addPlayerRealSpine(map, data) 
    end 

    if data.type == tostring(RaidMapTileType.T_PLAYER_CITY) then 

        local scale =  1
        
        if config.player_tank_common_scale and config.player_tank_common_scale ~= "" then 
            scale = tonumber(config.player_tank_common_scale)
        end 
        self.spine:setScale(0.8 * scale)

    elseif  data.type == tostring(RaidMapTileType.PLAYER_CITY) then 

        local scale =  1
        if config.player_other_common_scale and config.player_other_common_scale ~= "" then 
            scale = tonumber(config.player_other_common_scale)
        end 
        self.spine:setScale(0.6 * scale)
        
    end 
    
    self.spine:setCascadeOpacityEnabled(true)
    self:addChild(self.spine, 10)
    self.spineStartY = self.spine:getPositionY()

    if self.nameBg then 
        self.nameBg:setPositionX( self.spine:getPositionX() )
    end

    if CCCommonUtilsForLua:isFunOpenByKey("AtlantisBossRaid_debug") then 
        self.touchEffect = CCLoadSprite:createSprite("world_tile_white.png");
        self.touchEffect:setOpacity(128)
        self:addChild( self.touchEffect,1)
    end

end

function BaseTile:createHp()
    if self.hpBar ~= nil then return end
    self.hpBar = Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidProgressBlue"):create(self.data.cityDefValue)
    local size = self.hpBar:getContentSize()
    -- self.hpBar:setPositionX(size.width/-2)
    -- self.hpBar:setPositionY(size.height/-2)
    --self.hpBar:setScale(1.5)
    self.hpBar:setPositionX(-65)
    self.hpBar:setPositionY(-50)
    -- self.hpBar:setPositionY(-30)
    self:addChild(self.hpBar, 11)
end

function BaseTile:createName()
    local name = self.data.name
    local uid = PlayerInfoController:getUid()
    if uid == self.data.uid then 
        name = getLang("52226937") --52226937=我的城堡
    end
    self.nameBg = CCLoadSprite:createSprite("name_bg.png")
    self.nameBg:setPositionY(-70)
    self:addChild( self.nameBg, 11 )
    local numLabel = cc.Label:createWithSystemFont(name, "Helvetica", 36, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(255, 255, 255))
    if uid == self.data.uid then 
        numLabel:setColor(cc.c3b(219, 190, 76))
    end 
   
    numLabel:setPosition(self.nameBg:getContentSize().width/2,20)
    numLabel:setAnchorPoint(0.5, 0.5)
   -- numLabel:setScale(0.5)
    self.nameBg:addChild(numLabel)
end

function BaseTile:playMoveEffect(moveCallback, targetX, targetY )

    if tonumber(self.data.cityDefValue) <= 0 then 
        -- if cdEndTime ~= nil then 
        --     --死亡了，非玩家自身，自己做倒计时
        --     self.safeCdEndTime = tonumber(cdEndTime)
        --     self.safeCdEndTime = math.floor(self.safeCdEndTime)
        --     self.oneHpTime = math.floor(self.safeCdEndTime / 5)
        --     if self.m_entry then
        --         unscheduleLuaScriptFunc(self.m_entry)
        --         self.m_entry = nil
        --     end
        --     self.m_entry = scheduleLuaScriptFunc(self, self.update)
        -- end

        local atlasfile = "sk_castle_dead_face.atlas"
        local jsonfile = "castle_dead.json"
        local beAttackSelfEffect = utils.createSpineAnimation(atlasfile, jsonfile)
        if beAttackSelfEffect then
            self:addChild(beAttackSelfEffect)
            beAttackSelfEffect:setAnimation(0, "animation", false)
            
            local animTime = beAttackSelfEffect:call("getAnimationDuration", "animation")
            self.spine:stopAllActions()
            local fade_out = cc.FadeOut:create(animTime)
            local callfunc = cc.CallFunc:create(function()
                beAttackSelfEffect:removeFromParent()
                moveCallback(self, targetX, targetY)
                self:playeMoveEndEffect()
            end)
            local sequence = cc.Sequence:create( fade_out, callfunc)
            self.spine:runAction(sequence)
        end
        return
    end
    --先播放起飞特效，然后移动位置，然后播放放下特效
    local atlasfile = "sk_castle_rise_b_face.atlas"
    local jsonfile = "castle_rise_b.json"
    local beAttackSelfEffect = utils.createSpineAnimation(atlasfile, jsonfile) --B段动画，放在城堡上层
    if beAttackSelfEffect then
        self:addChild(beAttackSelfEffect)
        beAttackSelfEffect:setAnimation(0, "animation", false)

        --A动画，放在城堡下面
        local atlasfile = "sk_castle_rise_a_face.atlas"
        local jsonfile = "castle_rise_a.json"
        local aanim = utils.createSpineAnimation(atlasfile, jsonfile)
        if aanim then 
            self:addChild(aanim, 0)
            aanim:setAnimation(0, "animation", false)
        end
        
        local animTime = beAttackSelfEffect:call("getAnimationDuration", "animation")/2
        self.spine:stopAllActions()
        local fade_out = cc.FadeOut:create(animTime)
        self.spine:setPositionY( self.spineStartY )
        self.spine:setOpacity(255)
        local toPos = ccp(self.spine:getPositionX(), self.spineStartY + 200)
        local move_to = cc.MoveTo:create(animTime, toPos)
        local callfunc = cc.CallFunc:create(function()
            beAttackSelfEffect:removeFromParent()
            if aanim then aanim:removeFromParent() end
            moveCallback(self, targetX, targetY)
            self:playeMoveEndEffect()
        end)
        local spawn =  cc.Spawn:create(move_to,fade_out)
        local sequence = cc.Sequence:create( spawn, callfunc)
        self.spine:runAction(sequence)
    end
end

function BaseTile:playeMoveEndEffect()
    local atlasfile = "sk_castle_put_b_face.atlas"
    local jsonfile = "castle_put_b.json"
    local beAttackSelfEffect = utils.createSpineAnimation(atlasfile, jsonfile) --B段动画，放在城堡上层
    if beAttackSelfEffect then
        self:addChild(beAttackSelfEffect)
        beAttackSelfEffect:setAnimation(0, "animation", false)

        --A动画，放在城堡下面
        local atlasfile = "sk_castle_put_a_face.atlas"
        local jsonfile = "castle_put_a.json"
        local aanim = utils.createSpineAnimation(atlasfile, jsonfile)
        if aanim then 
            self:addChild(aanim, 0)
            aanim:setAnimation(0, "animation", false)
        end
        
        local animTime = beAttackSelfEffect:call("getAnimationDuration", "animation")/2
        self.spine:stopAllActions()
        local fadein = cc.FadeIn:create(animTime)
        self.spine:setPositionY( self.spineStartY + 200 )
        self.spine:setOpacity(0)
        local toPos = ccp(self.spine:getPositionX(), self.spineStartY)
        local move_to = cc.MoveTo:create(animTime, toPos)
        local callfunc = cc.CallFunc:create(function()
            beAttackSelfEffect:removeFromParent()
            if aanim then aanim:removeFromParent() end
        end)
        local spawn =  cc.Spawn:create(move_to,fadein)
        local sequence = cc.Sequence:create( spawn, callfunc)
        self.spine:runAction(sequence)
    end
end

function BaseTile:playDeathEffect(deathCallback, cdEndTime, targetX, targetY)

    if cdEndTime ~= nil then 
        --死亡了，非玩家自身，自己做倒计时
        self.safeCdEndTime = tonumber(cdEndTime)/1000 - getTimeStamp()
        self.safeCdEndTime = math.floor(self.safeCdEndTime)
        self.oneHpTime = math.floor(self.safeCdEndTime / 5)
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
        self.m_entry = scheduleLuaScriptFunc(self, self.update)
    end

    --先播放死亡，然后移动城堡，然后播放恢复动画
    local atlasfile = "sk_castle_dead_face.atlas"
    local jsonfile = "castle_dead.json"
    local beAttackSelfEffect = utils.createSpineAnimation(atlasfile, jsonfile)
    if beAttackSelfEffect then
        self:addChild(beAttackSelfEffect)
        beAttackSelfEffect:setAnimation(0, "animation", false)
        
        local animTime = beAttackSelfEffect:call("getAnimationDuration", "animation")
        self.spine:stopAllActions()
        local fade_out = cc.FadeOut:create(animTime)
        local callfunc = cc.CallFunc:create(function()
            beAttackSelfEffect:removeFromParent()
            deathCallback(self, targetX, targetY)
            self:playeMoveEndEffect()
        end)
        local sequence = cc.Sequence:create( fade_out, callfunc)
        self.spine:runAction(sequence)
    end

    self:deleteCurseTime()
end

function BaseTile:playeDeathEndEffect()
    self:showShield()
end


--显示恢复动画
function BaseTile:showShield()
    if self.shieldEffect then return end

    local atlasfile = "artillery_9022101.atlas"
    local jsonfile = "artillery_9022101.json"
    self.shieldEffect = utils.createSpineAnimation(atlasfile, jsonfile)
    ------dump(_animationObj)
    if self.shieldEffect then
        self:addChild(self.shieldEffect)
        self.shieldEffect:setAnimation(0, "animation", true)
    end
end

function BaseTile:hideShield()
    if self.shieldEffect then 
        self.shieldEffect:removeFromParent()
        self.shieldEffect = nil
    end
end

function BaseTile:makeCityId(level, raceType, isKing)
    if isKing then return 44999 end
    -- local id = 44100 - 1 + level
    -- if raceType == 2 then 
    --     id = 44200 - 1 + level
    -- elseif raceType == 3 then 
    --     id = 44300 - 1 + level
    -- elseif raceType == 4 then 
    --     id = 44400 - 1 + level
    -- elseif raceType == 5 then
    --     id = 44500 - 1 + level
    -- end
    local id = 44000 + raceType*100 - 1 + level
    return id
end

return BaseTile