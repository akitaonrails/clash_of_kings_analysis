

local AbyssWarBattleView = class("AbyssWarBattleView", function( )
	return PopupBaseView:create()
end)

local AbyssWarCard = Drequire("game.AbyssWar.AbyssWarCard")
local Utils = Drequire('game.formationTrain.utils.Utils')

local SpineCfg = {
    Hit = {json = 'Spine/Dungeon/pve_pengzhuang_face_out', atlas = 'Dungeon_face/sk_pve_pengzhuang_face_out', animation = 'animation', name = 'Hit', loop = false},
    Smoke = {json = 'Spine/Dungeon/pve_yan_face_out', atlas = 'Dungeon_face/sk_pve_yan_face_out', animation = 'animation', name = 'Smoke'},
    XuLi = {json = 'Spine/Dungeon/pve_juguang_face_out', atlas = 'Dungeon_face/sk_pve_juguang_face_out', animation = 'animation', name = 'XuLi'},
}

function AbyssWarBattleView:create(parmas)
    CCLoadSprite:call("loadDynamicResourceByName", "AbyssWar_map3")
    local view = AbyssWarBattleView.new()
	  cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/dungeon_face.plist')
    Drequire("game.AbyssWar.AbyssWarBattleView_ui"):create(view, 5)
	if view:initView(parmas) == false then
		return nil
	end
  	return view
end


function AbyssWarBattleView:ctor()
  
   
end


function AbyssWarBattleView:showPowerSpine(node,pos)
    local p = pos or ccp(40,40)
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

    local name  = self.isActionUp and "sk_AbyssWar_power_up" or "sk_AbyssWar_power_down"
    local _spineJson = _rootPath .. name..".json"
    local _spineAtlas = _rootPath .. name..".atlas"

    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
           animationObj:setToSetupPose()
           animationObj:setAnimation(0, "animation", false)
           node:addChild(animationObj)
           animationObj:setPosition(p)
           return animationObj
        end
    end

   return nil
end

function AbyssWarBattleView:setFightData(parmas)
    
	Dprint("setFightData", parmas)
    
	
	local dsPower =tonumber( parmas.currentPower ) - tonumber(parmas.power) 
    
    self.isActionUp = dsPower >= 0
    --
    self.ui.m_lblFight1:setString(CC_CMDITOA(parmas.currentPower))
    
    local currIndex = AbyssWarController:getInstance().currAreaInfo.index
    self.currPoint = AbyssWarController:getInstance():getPointInfo(AbyssWarController:getInstance():getCurrAreadIdAndType(),currIndex)


    local enemuyPower =  self.currPoint.power or 0 
	self.ui.m_lblFight2:setString(CC_CMDITOA(tonumber(enemuyPower)))
	
    
    local color = tonumber(enemuyPower) <= tonumber( parmas.currentPower ) and cc.c3b(18,195,38) or cc.c3b(213,43,43)
    self.ui.m_lblFight2:setColor(color)

    local index =   AbyssWarController:getInstance().currAreadId
    local bgName = "bg_abyssbattle_"..index..".png"
    local sf = CCLoadSprite:call("getSF",bgName)
	if sf then 
		self.ui.m_sprBg:setSpriteFrame(sf)
	end

	local pox =  self.ui.m_lblFight2:getPositionX() 
    local width = self.ui.m_lblFight2:getContentSize().width

     self.ui.m_pSpritePower2:setPositionX(pox - width -10)
    

	self.m_round =  1

     
    local  round = 1 --默认是1 

     if tonumber(parmas.currentPower) >=  tonumber(enemuyPower)  then
        round = 1
     else 

        local map   =  AbyssWarController:getInstance():getAreaInfo() 
        local rate =  (tonumber(enemuyPower) -  tonumber(parmas.currentPower)) * 100 / tonumber(enemuyPower)

        if  rate >= tonumber(map.power_gap) then
            round = 1
        else 
            round = 3
        end 
     end 
    

	
     self.result = parmas
	 --1 胜利 0 失败
	 self.m_fightData = {}
    
	 self.m_fightData.success = tonumber(parmas.result)  ==  0 and 1 or 0
 
	 self.m_fightData.rounds = {}
     
    
    
    
     --这里换个写法
	
	 if round == 3 then 
		--math.randomseed(os.time())
        local r = math.random(0, 100)
        local fightNum =r%3
     
        if fightNum == 0 then 
            self.m_fightData.rounds = {
                {success = 0},
                {success = 1},
                {success = self.m_fightData.success}
		    }
        elseif fightNum == 1 then
            -- body
            self.m_fightData.rounds = {
			{success = 1},
			{success = 0},
			{success = self.m_fightData.success}
		    }
        else 
            self.m_fightData.rounds = {
			{success = 0},
			{success = 0},
			{success = self.m_fightData.success}
            }
        end 
    
       

		
	 else 
	   
	   	self.m_fightData.rounds = { {success = self.m_fightData.success }}
	 end 
	 
     Dprint("self.m_fightData", self.m_fightData)
     
     self.isFightAction = true
end 
function AbyssWarBattleView:initRole()
    -- 初始化角色
    self.m_roles = {}
    local node =  AbyssWarCard:create()
	--AbyssWarCard:create()
    self.ui.m_nodeIcon1:removeAllChildren()
    self.ui.m_nodeIcon1:addChild(node)
    --local type1 = self.dungeonModel:getCurSoldier()
    --local color, curPower = DungeonBase:setDisplayPower(type1, self.monsterCfg.armtype, self.ui.m_lblFight1)
    table.insert(self.m_roles, node)

    node = AbyssWarCard:create(self.currPoint.enemy_icon)
    self.ui.m_nodeIcon2:removeAllChildren()
    self.ui.m_nodeIcon2:addChild(node)
    -- local monsterPower = self.mainCfg.power
    -- self.ui.m_lblFight2:setString(utils.splitNum(monsterPower))
    table.insert(self.m_roles, node)
end


function AbyssWarBattleView:playSpin(spineCfg, params)
    -- 播放动画
    params = params or {}
    local endCall = params.endCall
    local pos = params.pos or cc.p(0, 0)
    local parent = params.parent or self.ui.m_nodeEffect
    if spineCfg then
        local name = spineCfg.name
        local spine = Utils.createSpineLocal(spineCfg.json, nil, spineCfg.atlas)
        if spine then
            if not spine.loop then
                local function spineEventComplete(event)
                    spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
                    if endCall then
                        endCall()
                    end
                    spine:removeFromParent()
                end
                spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
                spine:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
            end
            spine:setAnimation(0, spineCfg.animation, spine.loop)
            parent:addChild(spine)
            spine:setPosition(pos)
        end
    end
end

function AbyssWarBattleView:playFight()
    self.ui.m_nodeRole1:setPositionX(-320)
    self.ui.m_nodeRole2:setPositionX(320)

    local andPowerAni = cc.Sequence:create(
        cc.MoveTo:create(0.2, cc.p(-62, -150)),
        cc.CallFunc:create(function ()
         --   self:showPowerSpine(self.ui.m_pNodePowerEffect,cc.p(0, 0))
        end)
    )
    self.ui.m_nodeRole1:runAction(andPowerAni)
    self.ui.m_nodeRole2:runAction(cc.MoveTo:create(0.2, cc.p(59, -150)))
    -- self.ui.m_nodeVS:setVisible(false)
    -- self.ui.m_nodeVS:runAction(cc.Sequence:create(cc.DelayTime:create(0.3), cc.CallFunc:create(function ()
    --     self.ui.m_nodeVS:setVisible(true)
    -- end)))

    self.ui.m_nodeStart:setCascadeOpacityEnabled(true)
    self.ui.m_nodeStart:setOpacity(0)
    self.ui.m_nodeStart:runAction(cc.Sequence:create(
        cc.FadeIn:create(0.5),
        cc.DelayTime:create(1),
        cc.FadeOut:create(0.5),
        cc.CallFunc:create(function ()
            if #self.m_fightData.rounds==1 then
                self:playRoundOne()
            else
                self:playRound()
            end
        end)
    ))
end

function AbyssWarBattleView:playRound()
    -- 每回合动画
    if self.m_round>#self.m_fightData.rounds then
        self:playFightEnd()
        return
    end
    local success = self.m_fightData.success
    local rounds = self.m_fightData.rounds
    local round = rounds[self.m_round]
    local roundResult = round.success -- 我这一回合的胜负
    
    local endX = {-80, 80}
    local fightRotation = {30, -30}
    --起手动画
    local spawn = {}
    for i = 1, 2 do
        local node = self.ui['m_nodeIcon'..i]
        local posX, posY = node:getPosition()
        local scaleTo = cc.ScaleTo:create(0.1, 1.1)
        scaleTo = cc.EaseBackIn:create(scaleTo)
        local moveTo = cc.MoveTo:create(0.2, cc.p(endX[i], posY))
        moveTo = cc.EaseBackIn:create(moveTo)
        local rotateTo = cc.RotateTo:create(0.2, fightRotation[i])
        rotateTo = cc.EaseBackIn:create(rotateTo)
        local _spawn = cc.Spawn:create(moveTo, rotateTo)
        local sequence = cc.Sequence:create(scaleTo,_spawn)
        local target = cc.TargetedAction:create(node, sequence)
        table.insert(spawn, target)
    end
    spawn = cc.Spawn:create(spawn)
    local sequence = cc.Sequence:create(spawn, cc.CallFunc:create(function ()
        self:runAction(CCShake:call("create", 0.2, 10.0))
        self:playSpin(SpineCfg.Hit)
     --   self:playProgress()
        self:backAction()
    end))
    self.ui.m_nodeHero:runAction(sequence)
end

function AbyssWarBattleView:playRoundOne()
    -- 一回合单独做
    local success = self.m_fightData.success
    local rounds = self.m_fightData.rounds
    local round = rounds[self.m_round]
    local roundResult = round.success -- 我这一回合的胜负
    
    local endX = {-80, 80}
    local fightRotation = {30, -30}
    local offX = {-300, 300}
    local offRotation = {-30, 30}
    local failIdx = 1
    local successIdx = 2
    if roundResult==1 then
        successIdx = 1
        failIdx = 2
    end
    --起手动画
    local spawn = {}
    --success
    local node = self.ui['m_nodeIcon'..successIdx]
    local posX, posY = node:getPosition()
    local scaleTo = cc.ScaleTo:create(0.5, 1.1)
    scaleTo = cc.EaseBackIn:create(scaleTo)

    local moveBack = cc.MoveTo:create(0.2, cc.p(offX[successIdx], posY))
    local rotateBack = cc.RotateTo:create(0.2, offRotation[successIdx])
    local spawn1 = cc.Spawn:create(moveBack, rotateBack)

    local moveTo = cc.MoveTo:create(0.1, cc.p(endX[successIdx], posY))
    -- moveTo = cc.EaseBackIn:create(moveTo)
    local rotateTo = cc.RotateTo:create(0.1, fightRotation[successIdx])
    -- rotateTo = cc.EaseBackIn:create(rotateTo)
    local spawn2 = cc.Spawn:create(moveTo, rotateTo)
    local shake = CCShake:call("createWithStrength", 1.2, 5, 10)
    local callF = cc.CallFunc:create(function ()
        self:playSpin(SpineCfg.XuLi, {parent = self.m_roles[successIdx]:getEffectNode()})
    end)
    local sequence = cc.Sequence:create(scaleTo,spawn1, callF, shake,spawn2)
    local target = cc.TargetedAction:create(node, sequence)
    table.insert(spawn, target)

    --falil
    node = self.ui['m_nodeIcon'..failIdx]
    posX, posY = node:getPosition()
    scaleTo = cc.ScaleTo:create(0.5, 1.1)
    scaleTo = cc.EaseBackIn:create(scaleTo)
    sequence = cc.Sequence:create(scaleTo)
    target = cc.TargetedAction:create(node, sequence)
    table.insert(spawn, target)

    spawn = cc.Spawn:create(spawn)
    sequence = cc.Sequence:create(spawn, cc.CallFunc:create(function ()
        self:runAction(CCShake:call("create", 0.2, 10.0))
        self:playSpin(SpineCfg.Hit)
        --self:playProgress()
        self:backAction()
    end))
    self.ui.m_nodeHero:runAction(sequence)
end

-- 后退返回动画
function AbyssWarBattleView:backAction()
    local rounds = self.m_fightData.rounds
    local round = rounds[self.m_round]
    local roundResult = round.success -- 我这一回合的胜负
    local startX = {-170, 170}
    local failIdx = 1
    local successIdx = 2
    if roundResult==1 then
        successIdx = 1
        failIdx = 2
    end
    local backX = {-320, 320}
    local dirs = {-1, 1}
    local spawn = {}
    
    
    if self.m_round == #rounds then
        -- 最后一回合失败方移出屏幕外
        local remoteX = {-320-250, 320+250}
        local node = self.ui['m_nodeIcon'..successIdx]
        local posX, posY = node:getPosition()
        local rotateTo = cc.RotateTo:create(0.5, 0)
        rotateTo = cc.EaseBackIn:create(rotateTo)
        local target = cc.TargetedAction:create(node, rotateTo)
        table.insert(spawn, target)
        local arr = {}
        local scaleTo1 = cc.ScaleTo:create(0.3, 1.5)
        scaleTo1 = tolua.cast(cc.EaseOut:create(scaleTo1, 2), "cc.ActionEase")
        local scaleTo = cc.ScaleTo:create(0.1, 1)
        scaleTo = cc.EaseBackIn:create(scaleTo)
        local moveTo = cc.MoveTo:create(0.5, cc.p(0, posY))
        moveTo = cc.EaseBackIn:create(moveTo)
        local sequence = cc.Sequence:create(moveTo, scaleTo1, scaleTo)
        table.insert(arr, sequence)
        sequence = cc.Sequence:create(arr)
        target = cc.TargetedAction:create(node, sequence)
        table.insert(spawn, target)

        -- fail
        arr = {}
        node = self.ui['m_nodeIcon'..failIdx]
        posX, posY = node:getPosition()
        rotateTo = cc.RotateTo:create(0.5, 0)
        rotateTo = cc.EaseBackIn:create(rotateTo)
        target = cc.TargetedAction:create(node, rotateTo)
        table.insert(spawn, target)
        sequence = cc.Sequence:create(cc.DelayTime:create(0.25), cc.CallFunc:create(function ()
            local _x = posX+(remoteX[failIdx]-posX)/2
            self:playSpin(SpineCfg.Smoke, {pos = cc.p(_x, posY-150)})
        end), cc.DelayTime:create(0.25), cc.CallFunc:create(function ()
            local _x = remoteX[failIdx]
            self:playSpin(SpineCfg.Smoke, {pos = cc.p(_x, posY-150)})
        end))
        target = cc.TargetedAction:create(node, sequence)
        table.insert(spawn, target)
        local jump = cc.JumpTo:create(0.5, cc.p(remoteX[failIdx], posY), 50, 2)
        table.insert(arr, jump)
        sequence = cc.Sequence:create(arr)
        target = cc.TargetedAction:create(node, sequence)
        table.insert(spawn, target)
    else
        -- 胜利方直接回去
        -- 失败方倒退在回去
        for i = 1, 2 do
            local arr = {}
            local node = self.ui['m_nodeIcon'..i]
            local posX, posY = node:getPosition()

            local rotateTo = cc.RotateTo:create(0.5, 0)
            rotateTo = cc.EaseBackIn:create(rotateTo)
            local target = cc.TargetedAction:create(node, rotateTo)
            table.insert(spawn, target)
            if i == failIdx then
                local jump = cc.JumpTo:create(0.5, cc.p(backX[i], posY), 50, 2)
                table.insert(arr, jump)

                local sequence = cc.Sequence:create(cc.DelayTime:create(0.25), cc.CallFunc:create(function ()
                    local _x = posX+(backX[failIdx]-posX)/2
                    self:playSpin(SpineCfg.Smoke, {pos = cc.p(_x, posY-150)})
                end), cc.DelayTime:create(0.25), cc.CallFunc:create(function ()
                    local _x = backX[failIdx]
                    self:playSpin(SpineCfg.Smoke, {pos = cc.p(_x, posY-150)})
                end))
                target = cc.TargetedAction:create(node, sequence)
                table.insert(spawn, target)
            end

            local scaleTo = cc.ScaleTo:create(0.2, 1)
            scaleTo = cc.EaseBackIn:create(scaleTo)
            local moveTo = cc.MoveTo:create(0.5, cc.p(startX[i], posY))
            moveTo = cc.EaseBackIn:create(moveTo)
            local sequence = cc.Sequence:create(moveTo, scaleTo)
            table.insert(arr, sequence)
            if i == successIdx then
                local delay = cc.DelayTime:create(0.5)
                table.insert(arr, delay)
            end
            sequence = cc.Sequence:create(arr)
            target = cc.TargetedAction:create(node, sequence)
            table.insert(spawn, target)
        end
    end
    spawn = cc.Spawn:create(spawn)
    local time = 0.3
    local sequence = cc.Sequence:create(spawn, cc.DelayTime:create(time), cc.CallFunc:create(function ()
        self.m_round = self.m_round+1
        self:playRound()
    end))
    self.ui.m_nodeHero:runAction(sequence)
end

function AbyssWarBattleView:playProgress()
    -- 第round回合的进度条动画
    local rounds = self.m_fightData.rounds
    local round = rounds[self.m_round]

    local tWidth = 240
    local time = 1
    for i = 1, 2 do
        local role = round[i]
        local from = role.from
        local to = role.hp
        local progress1 = tolua.cast(self.ui['m_progress'..i..'_1'], "ClippingRectangleNode")
        local progress2 = tolua.cast(self.ui['m_progress'..i..'_2'], "ClippingRectangleNode")
        local fromW = tWidth*from
        local toW = tWidth*to
        local rect = progress2:getClippingRegion()
        rect.width = toW
        if i == 1 then
            rect.x = tWidth-toW
        end
        progress2:setClippingRegion(rect)
        progress1:runAction(cc.ActionFloat:create(time, fromW, toW, function (nowW)
            rect = progress1:getClippingRegion()
            rect.width = nowW
            if i == 1 then
                rect.x = tWidth-nowW
            end
            progress1:setClippingRegion(rect)
        end))
    end
end

function AbyssWarBattleView:playFightEnd()
    -- body
    local success = self.m_fightData.success
    local successIdx = 1
    local failIdx = 2
    if success == 0 then
        successIdx = 2
        failIdx = 1
    end
    local spawns = {}
    local node = self.ui['m_nodeIcon'..successIdx]
    local posX, posY = node:getPosition()
    local moveTo = cc.MoveTo:create(0.1, cc.p(0, posY))
    local target = cc.TargetedAction:create(node, moveTo)
    table.insert(spawns, target)

    node = self.ui['m_nodeIcon'..failIdx]
    node:setVisible(false)
    -- local fadeOut = cc.FadeOut:create(0.2)
    -- node:setCascadeOpacityEnabled(true)
    -- target = cc.TargetedAction:create(node, fadeOut)
    -- table.insert(spawns, target)
    local sequence = cc.Sequence:create(cc.Spawn:create(spawns), cc.DelayTime:create(0.1), cc.CallFunc:create(function ()
        self:onFightEnd()
    end))
    self.ui.m_nodeHero:runAction(sequence)
end
--miniMap
function AbyssWarBattleView:initView(parmas)
	
	self:setFightData(parmas)
	self:initRole()
    self:playFight()
    return true
end


function AbyssWarBattleView:onFightEnd()
     self.isFightAction = false
    if self.m_fightData.success == 1 then
       local view = Drequire('game.AbyssWar.AbyssWarBattleSuccess'):create(self.result)
       PopupViewController:addPopupView(view)
    else 
         local view = Drequire('game.AbyssWar.AbyssWarBattleFailure'):create(self.result)
       PopupViewController:addPopupView(view)
    end
    -- local view = Drequire('game.dungeon.fight.DungeonResult'):create()
    -- PopupViewController:addPopupView(view)
end



function AbyssWarBattleView:onEnter()
	 -- UIComponent:call('hideReturnBtn')
	 -- gNotifierCenter:listen("AbyssWar_fight", self.onFightStart, self)
     UIComponent:call("showPopupView", 5)
      self.ui.m_btnBack:setVisible(false)
	  --AbyssWarController:getInstance():requestFight()
end 

function AbyssWarBattleView:onExit()
	self:unscheduleSelf()
    UIComponent:call("showPopupView", 0)
    gNotifierCenter:trigger("AbyssWar_Area")
    
    if self.isFightAction  then
      AbyssWarController:getInstance():updateFightData()
    end
	-- gNotifierCenter:ignore("AbyssWar_fight", self.onFightStart, self)
end 

function AbyssWarBattleView:unscheduleSelf()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function AbyssWarBattleView:onClickBack()
	 PopupViewController:call("goBackPopupView")
end 

return AbyssWarBattleView