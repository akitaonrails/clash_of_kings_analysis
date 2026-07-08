--这是一个垃圾的实现，它没有体现出任何设计，同时也出现在不应该出现的地方
--战斗中的技能本应在内置的战斗系统中，目前这个建议的技能处理小功能被放置在战斗UI中

local AtlantisBossRaidBattleSkill = class("AtlantisBossRaidBattleSkill")

function AtlantisBossRaidBattleSkill:play(map, data)
    if map == nil then return end
    --// 未知0
    -- none,
    -- // 随机攻击1
    -- random_attack,
    -- // 范围攻击2
    -- range_attack,
    -- // 召唤小怪3
    -- call_little_monster,
    -- // 小怪给boss增加 护盾 4 para1 增加的怪物id para2
    -- little_to_shield

    local type = tonumber(data.skillType)
    if type == 1 then 
        self:play_random_attack(map, data)
    elseif type == 2 then 
        self:play_range_attack(map, data)
    elseif type == 3 then 
        self:play_call_little_monster(map, data)
    elseif type == 4 then 
        ------dump(data)
        self:play_little_to_shield(map, data)
    elseif type == 5 then 
        self:play_random_attack(map, data)
    elseif type == 6 then  --点名
        self:play_roll_call(map, data)
    elseif type == 7 then  --阶段boss
        self:play_replace_sprite(map, data)
    elseif type == 8 then  --分身
        self:play_incarnation(map, data)
    elseif type == 9 then  --定点召唤 主要是服务器逻辑，前段跟技能3小怪召唤一样
        self:play_call_little_monster(map, data)
    end
end

--随机攻击1
function AtlantisBossRaidBattleSkill:play_random_attack(map, data)
    -- map:updateAllMonster()
    --------dump(data)
    -- --------dump(map)
    local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(data.skillId)
    -- local x = data.pointX --这是技能的发出点
    -- local y = data.pointY
    local uid = PlayerInfoController:getUid()
    local ctl = require("game.AtlantisBossRaid.battle.BattleController").getInstance()

    map:playMonsterAttackAnim( data.pointX, data.pointY )
    for _, v in pairs(data.skillInfo) do
        -- if PlayerInfoController:getUid() == v.uid then
        --     CCSafeNotificationCenter:postNotification("atlantis_attack_self")
        -- end
        local x = v.x
        local y = v.y

        self:playFlyEffect(map, config.effect, x, y, data.pointX, data.pointY, config.trajectory_time or 2, tonumber(v.nowHp)>0 )

        --玩家减血
        map:beAttack(x, y, v.subHp, v.nowHp)

        --播放跑马灯
        if v.uid == uid and ctl.tuid ~= uid then 
            --此处做一个特殊处理，为了优化网络请求，此时当前玩家的hp可能不及时同步刷新，这里直接刷新一次
            ctl:updateCurrentPlayerHp(v.nowHp)
            -- ------dump("技能打到自己了")
            -- ------dump(v.nowHp)

            local str = getLang("52585147",getLang(config.name), v.subHp, v.nowHp)
            --52585147=你的主堡遭受到{0}的攻击失去{1}点耐久度还剩余{2}点耐久度。
            --（{0}：技能名称，{1}：失去的耐久度数量，{2}：剩余的耐久度数量）
            self:showTips(str)
        end
        if v.uid == ctl.tuid and ctl.baseinfo ~= nil and self:isShowTips(map,tonumber(v.nowHp),tonumber(ctl.baseinfo.tArray[1].maxCityDefValue)) then 
           -- local str = ""
            -- if ctl.tuid == uid then 
            --     if ctl.baseinfo ~= nil then 
            --         local atthp = math.floor(tonumber(v.subHp)/tonumber(ctl.baseinfo.tArray[1].maxCityDefValue)*100)
            --         if atthp<= 0 then 
            --             atthp = 1
            --         end
            --         str = getLang("52585150", getLang(config.name), atthp, math.ceil(tonumber(v.nowHp)/tonumber(ctl.baseinfo.tArray[1].maxCityDefValue)*100)  )
            --     end
            --     --"52585150=你的主堡遭受到{0}的攻击失去{1}%的血量,还剩余{2}%的血量。
            --     --（{0}：技能名称，{1}：失去的百分比血量，{2}：剩余的百分比血量）"
            -- else 
             --   if ctl.baseinfo ~= nil then 
                 local   str = getLang("52585148", ctl.tname, getLang(config.name), math.ceil(tonumber(v.nowHp)/tonumber(ctl.baseinfo.tArray[1].maxCityDefValue)*100)  )
               -- end
                --52585148=防御者{0}受到双头恶鲨的攻击,还剩余{1}%的血量。
                --（{0}：防御者玩家名称  {1}：防御者剩余血量）
           -- end
            self:showTips(str)
        end
    end

end
function AtlantisBossRaidBattleSkill:isShowTips(map,nowHp,maxHp)
    local percent = tonumber(nowHp) * 100 /tonumber(maxHp)
    
    for index = 1,#map.TPlayerTpsNum do
       
        local nextIndex   =   index  + 1
        if nextIndex > #map.TPlayerTpsNum then  nextIndex =  #map.TPlayerTpsNum  end  --最后一个为0了， 不判断
        local p = map.TPlayerTpsNum[index]
        local p1 = map.TPlayerTpsNum[nextIndex]
        
        if  percent >= p1 and percent < p and (not map.TPlayerTpsState[tostring(p)])  then
            map.TPlayerTpsState[tostring(p)] = true 
            return true 
        end 
    end 

    return false   
end  

function AtlantisBossRaidBattleSkill:showTips(str)
    local _worldTime = GlobalData:call("shared"):call("getWorldTime") 
    _worldTime = _worldTime * 1000
    _worldTime = GlobalData:call("shared"):call("renewTime", _worldTime)
    local _time = _worldTime + 1000 * 60
    CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, str, FlyHintType.FLY_HINT_NORMAL)
end

--范围攻击2
function AtlantisBossRaidBattleSkill:play_range_attack(map, data)
    -- map:updateAllMonster()
    --------dump(data)
    local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(data.skillId)
    local uid = PlayerInfoController:getUid()
    local ctl = require("game.AtlantisBossRaid.battle.BattleController").getInstance()

    map:playMonsterAttackAnim( data.pointX, data.pointY )

    local atlasfile = config.effect ..".atlas"
    local jsonfile = config.effect ..".json"
    local animtime = 0
    -- local sw = true
    for _, v in pairs(data.skillInfo) do
        -- local x = v.x
        -- local y = v.y
        
        local _animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
        if _animationObj then
            local p = map:getPointByTile(tonumber(v.x), tonumber(v.y) ,false)
            _animationObj:setPosition( p )
            map.effectNode:addChild(_animationObj)
            _animationObj:setAnimation(0, "animation", false)

            if animtime == 0 then 
                animtime = _animationObj:call("getAnimationDuration", "animation")
            end
        
            -- _animationObj:stopAllActions()
            _animationObj:runAction(utils.getDelayAction(animtime, function (  )
                _animationObj:removeFromParent()
            end))
        end
        -- local t = 0
        -- if sw then 
        --     t = 0.1
        -- end
        -- sw = not sw
        -- map:runAction(utils.getDelayAction(t, function()
        --     self:playEffect(map, config.effect, x, y )
        -- end))
    end

    for _, v in pairs(data.skillInfo) do
        
        --玩家减血
        if v.subHp ~= nil then 
            local x = v.x
            local y = v.y
            map:beAttack(x, y, v.subHp, v.nowHp)
        end
        
        --播放跑马灯
        if v.uid == uid and ctl.tuid ~= uid then 
            --此处做一个特殊处理，为了优化网络请求，此时当前玩家的hp可能不及时同步刷新，这里直接刷新一次
            ctl:updateCurrentPlayerHp(v.nowHp)
            ------dump("技能打到自己了")
            ------dump(v.nowHp)

            local str = getLang("52585147",getLang(config.name), v.subHp, v.nowHp)
            --52585147=你的主堡遭受到{0}的攻击失去{1}点耐久度还剩余{2}点耐久度。
            --（{0}：技能名称，{1}：失去的耐久度数量，{2}：剩余的耐久度数量）
            self:showTips(str)
        end
        if v.uid == ctl.tuid and ctl.baseinfo ~= nil and self:isShowTips(map,tonumber(v.nowHp),tonumber(ctl.baseinfo.tArray[1].maxCityDefValue)) then 
            -- if ctl.tuid == uid then 
            --     if ctl.baseinfo ~= nil then 
            --         local atthp = math.floor(tonumber(v.subHp)/tonumber(ctl.baseinfo.tArray[1].maxCityDefValue)*100)
            --         if atthp<= 0 then 
            --             atthp = 1
            --         end
            --         str = getLang("52585150", getLang(config.name), atthp, math.ceil(tonumber(v.nowHp)/tonumber(ctl.baseinfo.tArray[1].maxCityDefValue)*100)  )
            --     end
            --     --"52585150=你的主堡遭受到{0}的攻击失去{1}%的血量,还剩余{2}%的血量。
            --     --（{0}：技能名称，{1}：失去的百分比血量，{2}：剩余的百分比血量）"
            -- else 
               -- if ctl.baseinfo ~= nil then 
             local str = getLang("52585148", ctl.tname, getLang(config.name), math.ceil(tonumber(v.nowHp)/tonumber(ctl.baseinfo.tArray[1].maxCityDefValue)*100)  )
               -- end
                --52585148=防御者{0}受到双头恶鲨的攻击,还剩余{1}%的血量。
                --（{0}：防御者玩家名称  {1}：防御者剩余血量）
            --end
            self:showTips(str)
        end
    end
    
end

--召唤小怪3
function AtlantisBossRaidBattleSkill:play_call_little_monster(map, data)
    --------dump(data)
    map:updateAllMonster()
    local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(data.skillId)
    for _, v in pairs(data.skillInfo) do
        local d = {}
        d.occupyNum = v.occupyNum
        d.type = v.pointType or "2"
        d.monsterId = v.monsterId
        d.hp = v.hp
        d.maxHp = v.maxHp
        d.isShield = "0"
        d.x = v.x
        d.y = v.y
        map:showTile(d, true)
        self:playEffect(map, config.effect, v.x, v.y )
    end
    gNotifierCenter:trigger("MSG_UPDATE_HEADIMAGE") --慎用
    self:playEffect(map,"sk_kongluo_zhtx",data.pointX,data.pointY)
end

--小怪给boss增加 护盾 4 para1 增加的怪物id para2
function AtlantisBossRaidBattleSkill:play_little_to_shield(map, data)

    local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(data.skillId)

    for _, v in pairs(data.skillInfo) do
        local d = {}
        d.x = data.pointX
        d.y = data.pointY
        d.targetPointX = v.targetPointX
        d.targetPointY = v.targetPointY
        map:addBossBlessing(d,config.effect)
    end
end

--分身技能  boss归位需要走推送 push.newDungeon.boss.return
function AtlantisBossRaidBattleSkill:play_incarnation(map, data)
      
     --  Dprint("@@@@分身")
        --map:checkMap()
        map:updateAllMonster()
    
        local d = {}
        d.x = data.pointX
        d.y = data.pointY 

        local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(data.skillId)
       
        local callBack  =   function()  --这里换位置 然后 再召唤 
            
            map:reSpriteByType("7")
           -- map:checkMap()
           -- map:reSpriteByType("3")
             --这里需要换位置 并召唤怪物
            for k,v in pairs(data.skillInfo) do  --先走替换位置，
                if v.pointType == "3" then  --w boss
                    map:onChangeMove(d,{x= v.x,y= v.y})
                    break
                end 
            end 
            --map:checkMap()
            for k,v in pairs(data.skillInfo) do  --再走分身 
                if v.pointType == "7" then --boss  分身 
                        local td = {}
                        td.occupyNum = "9"
                        td.type = v.pointType 
                        td.monsterId = v.monsterId
                        td.hp = v.hp
                        td.maxHp = v.maxHp
                        td.x = v.x
                        td.y = v.y

                        --Dprint("@@@召唤分身"..v.x .."_"..v.y)
                        map:showTile(td, true)
                end 

            end 
           -- map:checkMap()
            gNotifierCenter:trigger("MSG_UPDATE_HEADIMAGE")
            --Dprint("@@@==============召唤结束================")
        end 
        map:separationRoll(d,callBack)

end 
    


--点名技能 targetPointX  targetPointY 两个阶段 一阶段连连，二阶段爆炸
function AtlantisBossRaidBattleSkill:play_roll_call(map, data)
     

    local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(data.skillId)
    local uid = PlayerInfoController:getUid()
    local ctl = require("game.AtlantisBossRaid.battle.BattleController").getInstance()

    map:playMonsterAttackAnim( data.pointX, data.pointY )
   -- addReleaserInfo
    --判断
    local sInfo =  data.skillInfo[1]
    if  not sInfo then 
        
        return 
    end 
    if sInfo.isSkillSecondHurt == "1" then  --二阶段伤害
        local p = {}
        p.x = data.pointX
        p.y = data.pointY
        
        local s = {} 
        s.sType = tostring(6)
        s.range = 2

       -- map:deleteReleaserInfo(p,s)
       map:removeMonsterPlayAction(p) --播完动画后删除
      --  map:removeMonster(p)

        for k,v in pairs(sInfo.attackArray) do
        --被击特效 玩家掉血
            --特效没有配置先注释掉
            
          --  self:playFlyEffect(map, config.effect, v.x, v.y, data.pointX, data.pointY, config.trajectory_time or 2, tonumber(v.nowHp)>0 )
            map:beAttack(v.x, v.y, v.subHp, v.nowHp)
        end 

        
        -- 下面处理掉血
    else  --一阶段
         local d = {}
         d.x = sInfo.targetPointX
         d.y = sInfo.targetPointY
         d.cdEndTime = data.cdEndTime
         
         local p = {}
         p.x = data.pointX
         p.y = data.pointY

         local s = {} 
         s.sType = tostring(6)
         s.range = 2

         map:addReleaserInfo(p,d,s)
    end 
  
  
end

--boss转阶段专用  newMonsterId 
function AtlantisBossRaidBattleSkill:play_replace_sprite(map, data)

    

    local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(data.skillId)

	if  config  then 

        local stageImage = config.stageImage
        local stageText = config.stageText

        if stageImage and stageText  then 
             local param = {}
             param.stageImage = stageImage
             param.stageText = stageText
             gNotifierCenter:trigger("MSG_CHANGE_STAGE",param)
         end 
    end 

    local  params =  data.skillInfo[1]
    if not params then  return end 
    
    for _, v in pairs(params.clearPointInfo) do
            local d = {}
            d.x = v.x
            d.y = v.y
            map:removeMonster(d)
    end
   

    if  params.oldX  == params.newX and   params.oldY  == params.newY then 
        local   d = {} --释放技能的人单处理 动画完成后，刷新战场
        d.x = data.pointX
        d.y = data.pointY
        map:updateBossBySkillChange(d)
    else 
        local od = {} 
        od.x = params.oldX
        od.y = params.oldY

        local nd = {}
        nd.x =  params.newX
        nd.y =  params.newY
        map:updateBossBySkillChangeAndPos(od,nd)
    end 
    
  

end
function AtlantisBossRaidBattleSkill:playEffect(map, effect, x, y)
    --播放技能动画
    -- CCLoadSprite:call("loadDynamicResourceByName", effect)
    local atlasfile = effect ..".atlas"
    local jsonfile = effect ..".json"
    ------dump("播放技能特效")
    ------dump( effect )
    local _animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
    ------dump( _animationObj )
    --------dump(_animationObj)
    if _animationObj then
        local p = map:getPointByTile(tonumber(x), tonumber(y) ,false)
        _animationObj:setPosition( p )
        -- _animationObj.tag = x..y
        map.effectNode:addChild(_animationObj)
        _animationObj:setAnimation(0, "animation", false)

        local animTime = _animationObj:call("getAnimationDuration", "animation")
        _animationObj:stopAllActions()
        _animationObj:runAction(utils.getDelayAction(animTime, function (  )
            _animationObj:removeFromParent()
        end))
    end
end

function AtlantisBossRaidBattleSkill:playFlyEffect(map, effect, targetX, targetY, sourceX, sourceY, flyTime, hasFly )
    CCLoadSprite:call("loadDynamicResourceByName", effect)
    local atlasfile = effect ..".atlas"
    local jsonfile = effect ..".json"

    ------dump("播放能飞的技能")
    ------dump( effect )
    ------dump( targetX )
    ------dump( targetY )
    ------dump( sourceX )
    ------dump( sourceY )

    --如果当前技能打击的玩家最后是死亡状态，不播放飞入的动画，直接炸
    if hasFly == false then 
        local _animationObj = utils.createSpineAnimation("sk_kongluo_kzsj.atlas", "sk_kongluo_kzsj.json")
        if _animationObj then
            local p = map:getPointByTile(tonumber(targetX), tonumber(targetY) ,false)
            _animationObj:setPosition( p )
            map.effectNode:addChild(_animationObj)

            _animationObj:setAnimation(0, "animation", false)
            local animTime = _animationObj:call("getAnimationDuration", "animation")
            _animationObj:runAction(utils.getDelayAction(animTime, function (  )
                _animationObj:removeFromParent()
            end))
        end
        return 
    end

    local _animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
    ------dump( _animationObj )

    if _animationObj then
        local p = map:getPointByTile(tonumber(sourceX), tonumber(sourceY) ,false)
        _animationObj:setPosition( p )
        map.effectNode:addChild(_animationObj)
        _animationObj:setAnimation(0, "animation", true)

        local function callBack() --飞行动画moveto 播放完成后，播放这个
            _animationObj:removeFromParent()
            local _animationObj1 = utils.createSpineAnimation("sk_kongluo_kzsj.atlas", "sk_kongluo_kzsj.json")
            if _animationObj1 then 
                _animationObj1:setAnimation(0, "animation", false)
                local animTime = _animationObj1:call("getAnimationDuration", "animation")
                _animationObj1:runAction(utils.getDelayAction(animTime, function (  )
                    _animationObj1:removeFromParent()
                end))
            end 
           
        end

        local animTime = tonumber(flyTime)--_animationObj:call("getAnimationDuration", "ball_fly")
        local targetP = map:getPointByTile(tonumber(targetX), tonumber(targetY) ,false)
        local move_to = cc.MoveTo:create(animTime,targetP)
        local func = cc.CallFunc:create(callBack)
		local sequence = cc.Sequence:create(move_to, func)
        _animationObj:runAction(sequence)
    end
end

return AtlantisBossRaidBattleSkill