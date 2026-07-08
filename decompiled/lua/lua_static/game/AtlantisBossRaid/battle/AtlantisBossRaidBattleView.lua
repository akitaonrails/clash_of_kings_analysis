--战斗界面

if BattleUtils == nil then 
	require("game.AtlantisBossRaid.battle.BattleUtils")
end

local AtlantisBossRaidBattleView = class("AtlantisBossRaidBattleView", PopupBaseView)

function AtlantisBossRaidBattleView:create(mapname, raidConfig)

	CCLoadSprite:call("loadDynamicResourceByName", "kongluoboss_face")
	CCLoadSprite:call("loadDynamicResourceByName", "pveboss_common_face")

    local view = AtlantisBossRaidBattleView.new()
    Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidBattleView_ui"):create(view, 0)
    if view:initView(mapname, raidConfig) then
        return view
    end
end

function AtlantisBossRaidBattleView:initView(mapname, raidConfig)
	self.raidConfig = raidConfig
	self.isPlay= false  -- 暂时先不使用 （开场后10秒再放）
	CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuide_ytlds_duihua_face") --这个是为了引导对话做的，里面有引导用的半身像
	CCLoadSprite:call("loadDynamicResourceByName", "AtlantisBossRaid_face")
	self.ctl = require("game.AtlantisBossRaid.battle.BattleController").getInstance()	
	self.ctl:setView(self)

	CCLoadSprite:call("loadDynamicResourceByName", "eight_kingdom_map_1")
    -- BattleUtils.initBattleView(self)

    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)

    self.tileMap = Drequire("game.RaidSystem.map.RaidMap").new()
	self.ctl:setMap(self.tileMap)
	local size = self:getContentSize()
	size.height = size.height - 400
	self.tileMap:setContentSize(size)
	-- self.tileMap:setViewportSize(size)
	self.tileMap:setPositionY(200)
    self.ui.m_map:addChild( self.tileMap )
	self.tileMap:setWorldGetCallback(function(tbl)
		--播放剧情动画
		--此处要播放引导动画，每个副本关卡仅播放一次，再此进入相同管钱不再播放
		-- self.getWorldDataed = true
    	-- self:playGuide()
		
		--跳转到玩家自己城堡的位置
		self.tileMap:updateMapTiledBuff(tbl.info)
		
		if self.gotot == nil then 
			self.gotot = false
			local uid = PlayerInfoController:getUid()
			for _, v in pairs(tbl.info) do
				if uid == v.uid then 
					self.tileMap:gotoTile(tonumber(v.x), tonumber(v.y))
					return
				end
			end
		end

		
	end)

	--- luaxml_raid_map_info 地图建筑信息

	local  map_tiled_num = string.split(self.raidConfig.map_xy,";")
	local  row =  tonumber(map_tiled_num[1])  
	local  col =  tonumber(map_tiled_num[2])  
    self.tileMap:setMap(mapname..".tmx", row, col, 256, 128, self.ctl.ctl.raidId, "luaxml_raid_map_info", cc.rect(480, -190,  (row -1 )*256, (col + 4)*128 + 190),self.raidConfig.map_info)
	 

	local mapInfo  =  self.tileMap.mapConfig

	if mapInfo then 
      for  i,v in pairs(mapInfo) do 
		 if v.type == "3" then 
		     
		
			local afile = "sk_huifuqu_face.atlas"
	        local jfile = "sk_huifuqu.json"
			local ps = string.split(v.pos,",")
            local g = utils.createSpineAnimation(afile, jfile)
			if g then 
				local rp = self.tileMap:getPointByTile(tonumber(ps[1]) ,tonumber(ps[2]),false) --策划说，这个建筑就放这里
				g:setPosition(rp)
				g:setAnimation(0, "animation", true)
				self.tileMap.groundEffect:addChild(g)
			end
		 end 
	  end 
	end 
	--加一个虚拟建筑，这个建筑会恢复区域的一个标志性建筑，为了好看，没啥功能
	-- local atlasfile = "sk_jitan_face.atlas"
    -- local jsonfile = "jitan_face.json"
    -- self.recoverBuild = utils.createSpineAnimation(atlasfile, jsonfile)
    -- ------dump(_animationObj)
    -- if self.recoverBuild then
	-- 	local rp = self.tileMap:getPointByTile(29, 25, false) --策划说，这个建筑就放这里 恢复区域 
	-- 	rp.y = rp.y+ 128/2
	-- 	self.recoverBuild:setPosition(rp)
    --     self.recoverBuild:setAnimation(0, "animation", true)
	-- 	self.tileMap.buildingNode:addChild(self.recoverBuild)
	-- end

	-- local afile = "sk_guanghuan_face.atlas"
	-- local jfile = "guanghuan_face.json"
	-- local ps = { {27,26, -256/4, 0}, {27,23, 0, 128/4}, {30,26, 0, -128/4}, {30,23, 256/4, 0}, 
	-- 			{30,25, 256/4, -128/4},{30,24, 256/4, -128/4},  {29,23, 256/4, 128/4},{28,23, 256/4, 128/4}, 
	-- 			{27,24, -256/4, 128/4},{27,25, -256/4, 128/4}, {28,26, -256/4, -128/4},{29,26, -256/4, -128/4}}
	-- for i=1,#ps do 
	-- 	local g = utils.createSpineAnimation(afile, jfile)
	-- 	if g then 
	-- 		local rp = self.tileMap:getPointByTile(ps[i][1], ps[i][2], false) --策划说，这个建筑就放这里
	-- 		rp.x = rp.x + ps[i][3]
	-- 		rp.y = rp.y + ps[i][4]
	-- 		g:setPosition(rp)
	-- 		g:setAnimation(0, "guanghuan", true)
	-- 		self.tileMap.groundEffect:addChild(g)
	-- 	end
	-- 	local gs = utils.createSpineAnimation(afile, jfile)
	-- 	if gs then 
	-- 		local rp = self.tileMap:getPointByTile(ps[i][1], ps[i][2], false) --策划说，这个建筑就放这里
	-- 		rp.x = rp.x + ps[i][3]
	-- 		rp.y = rp.y + ps[i][4]
	-- 		gs:setPosition(rp)
	-- 		gs:setAnimation(0, "lizi", true)
	-- 		self.tileMap.virtualBuildingNode:addChild(gs)
	-- 	end
	-- end
	
	--init all ui component
	self.BattleSkillGroup = Drequire("game.AtlantisBossRaid.battle.component.BattleSkillGroup").new(self.ui)
	self.BattleTopPanel = Drequire("game.AtlantisBossRaid.battle.component.BattleTopPanel").new(self.ui)
	self.BattleBottomAttackPanel = Drequire("game.AtlantisBossRaid.battle.component.BattleBottomAttackPanel").new(self.ui,self.tileMap)
	self.BattleBottomAttackPanel:setCDEndTimeCallback( function() 
		self.ctl:getBaseInfo() 
	end )
	self.BattleBottomDeathPanel = Drequire("game.AtlantisBossRaid.battle.component.BattleBottomDeathPanel").new(self.ui, self.tileMap)
	self.BattleBottomDeathPanel:setCDEndTimeCallback( function() 
		self.ctl:getBaseInfo() 
	end )

	registerScriptObserver(self, self.onSelfBeAttack, "atlantis_attack_self")

	self.ctl:getBaseInfo()	

    registerScriptObserver(self, self.onOver, "RaidSystem_Over")
	registerScriptObserver(self, self.udpateSkillGroup, "AtlantisBossRaid_PlaySkill")
	-- registerScriptObserver(self, self.onlyBossToBtnStatus, "RaidSystem_onlyBoss")
    -- registerScriptObserver(self, self.addMonsterToBtnStatus, "RaidSystem_addMonster")

	

    return true
end

function AtlantisBossRaidBattleView:udpateSkillGroup()
	local data = RaidSystem.getInstance().skillData
	self.BattleSkillGroup:updateIconCD(data)
end

function AtlantisBossRaidBattleView:onlyBossToBtnStatus()
	if self.BattleBottomAttackPanel ~= nil then 
		self.BattleBottomAttackPanel:onlyBossToBtnStatus()
	end
end

function AtlantisBossRaidBattleView:addMonsterToBtnStatus()
	if self.BattleBottomAttackPanel ~= nil then 
		self.BattleBottomAttackPanel:addMonsterToBtnStatus()
	end
end

function AtlantisBossRaidBattleView:onControlButtonSelf() --跳转到自己的堡垒
	local cellxy = self.tileMap:findTileCellXYByUID(PlayerInfoController:getUid())

	if cellxy then
		self.tileMap:gotoTile(tostring(cellxy.x), tostring(cellxy.y))
	end 

end
function AtlantisBossRaidBattleView:guideComplete()
	unregisterScriptObserver(self, "guide_end")
	BattleUtils.initBattleView(self)
end

function AtlantisBossRaidBattleView:playGuide()
	local record = CCUserDefault:sharedUserDefault():getStringForKey("AtlantisBossGuide")
	if record ~= self.raidConfig.id and self.raidConfig.guideid ~= nil and self.raidConfig.guideid ~= "" then 
		registerScriptObserver(self, self.guideComplete, "guide_end")
		CCUserDefault:sharedUserDefault():setStringForKey("AtlantisBossGuide", self.raidConfig.id)
		CCUserDefault:sharedUserDefault():flush()
	else	
		self.ui.m_top:setVisible(false)
		self.ui.m_bottomAttack:setVisible(false)
		self.ui.m_bottomAttack:setPositionY(-1000)
		self.ui.m_bottomDeath:setPositionY(-1000)
		local t = Drequire("game.AtlantisBossRaid.battle.component.CoundDown").create()
		local size = self:getContentSize()
		--t:setPosition( ccp(size.width/2, size.height/2))
		self.ui.m_guideNode:addChild(t)
		t:play(function()
			self.ui.m_top:setVisible(true)
			self.ui.m_bottomAttack:setPositionY(0)
			self.ui.m_bottomDeath:setPositionY(0)
			self.ui.nodeCommon:setVisible(true)
			BattleUtils.initBattleView(self)
			
		end)
	end
end

function AtlantisBossRaidBattleView:updateTop(baseinfo, endTime)
	self.BattleTopPanel:initUI(baseinfo)
	self.BattleTopPanel:setPlayerHP( baseinfo.tArray[1].cityDefValue, baseinfo.tArray[1].maxCityDefValue )
	self.BattleTopPanel:setBossHP( baseinfo.bossArray[1].hp, baseinfo.bossArray[1].maxHp )
	self.BattleTopPanel:setLeftTime( endTime )

	self.BattleSkillGroup:setSkills( baseinfo.bossArray[1].skillArray )
	
	if self.initTop then return end
	self.initTop = true
end

function AtlantisBossRaidBattleView:updateBottomAttack(baseinfo, inSafe)
	self.BattleBottomAttackPanel:initUI(baseinfo.userHp)
	self.BattleBottomAttackPanel:setActive( not inSafe )
	self.BattleBottomAttackPanel:setInfo( baseinfo.userHp, baseinfo.restoreHpNum, baseinfo.totalNum )
	self.ui.m_armyNumTxt:setString( self.ctl.armyNum )
	self.ui.m_armyLevelTxt:setString( self.ctl.armyLevel )

	-- 这个向外迁移
	self.ui.m_aliveNum:setString( (tonumber(baseinfo.totalNum) - tonumber(baseinfo.restoreHpNum)).."/"..baseinfo.totalNum )
	self.ui.m_deathNum:setString(  baseinfo.restoreHpNum)
end

function AtlantisBossRaidBattleView:updateBottomDeath(baseinfo, inSafe)
	self.BattleBottomDeathPanel:initUI(baseinfo.userHp)
	self.BattleBottomDeathPanel:setActive( inSafe )
	self.BattleBottomDeathPanel:setHp(baseinfo.userHp)
	self.BattleBottomDeathPanel:setSafeCDEndTime( self.ctl.safeCdEndTime )
end

function AtlantisBossRaidBattleView:JustUpdateBottomHp(hp)
	-- self.BattleBottomDeathPanel:setHp(hp)
	self.BattleBottomAttackPanel:setHp(hp)
end

function AtlantisBossRaidBattleView:updateBottomInfo(baseinfo)
	self.BattleBottomAttackPanel:setMoveCDTime( self.ctl.moveCdEndTime )
	self.BattleBottomAttackPanel:setAttackCDTime( self.ctl.attackCdEndTime )
	self.BattleBottomDeathPanel:setSafeCDEndTime( self.ctl.safeCdEndTime )
end

function AtlantisBossRaidBattleView:showAttackEffect()
	self.BattleBottomDeathPanel:showAttackEffect()
end


function AtlantisBossRaidBattleView:changeStage(param) --转阶段提示
	local t = Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidStageView"):create(param)
	local size = self:getContentSize()
	--t:setPosition( ccp(0, size.height/2))
	self:addChild(t)
end 


function AtlantisBossRaidBattleView:updateAtkHead(tbl)
	self.BattleBottomAttackPanel:updateAtkHead(tbl)
end 
 -- tale x,y  
function AtlantisBossRaidBattleView:viewCurse(tbl) -- 删除诅咒 或者添加诅咒时 将诅咒目标发送过
    
    
	if  not self.tileMap:isMySelfForMap(tbl) then  -- 如果不是自己不需要做判断
		
		return 
	end 

	local nodeVisible = self.ui.m_pSpriteCurse:isVisible()
	local isVisible = self.tileMap:isViewCurse(tbl)
     
	
	if  nodeVisible  == isVisible then  return end  --如果已经是显示状态，那就不进行操作

	
	self.ui.m_pSpriteCurse:setVisible(isVisible)
     
	if isVisible then 
		--Dprint("@@@@播动画")
		self.ui.m_pSpriteCurse:stopAllActions()
		self.ui.m_pSpriteCurse:setOpacity(0)
		local fadeIn   = cc.FadeIn:create(1)
		local delay    = cc.DelayTime:create(0.5)
		local fadeOut  = cc.FadeOut:create(1)
		local sequence = cc.Sequence:create(fadeIn,fadeOut)
		local action   = cc.RepeatForever:create(sequence)
		self.ui.m_pSpriteCurse:runAction(action)
	else 
		--Dprint("@@@@停止动画")
		self.ui.m_pSpriteCurse:stopAllActions()
	end 

end 
function AtlantisBossRaidBattleView:cleanSkillGroup()
	self.BattleSkillGroup:cleanSkillNode()
end 
function AtlantisBossRaidBattleView:onEnter()
    self:playGuide()
    BattleUtils.unMoveScene()
	registerScriptObserver(self, self.onAndroidKeyBack, "msg.notify.keyBack.Clicked")
	gNotifierCenter:listen("MSG_CHANGE_STAGE", self.changeStage, self) 
	gNotifierCenter:listen("MSG_UPDATE_HEADIMAGE", self.updateAtkHead, self) 
	gNotifierCenter:listen("MSG_VIVE_CURSE", self.viewCurse, self) 
	gNotifierCenter:listen("MSG_CLEAN_SKILLGROUP", self.cleanSkillGroup, self) 
end

function AtlantisBossRaidBattleView:onExit()
	self.ctl:clean()
	self.tileMap:destroy()
	self.BattleTopPanel:Destroy()
	self.BattleBottomAttackPanel:Destroy()
	self.BattleBottomDeathPanel:Destroy()
	unregisterScriptObserver(self, "atlantis_attack_self")
    unregisterScriptObserver(self, "RaidSystem_Over")
	unregisterScriptObserver(self, "guide_end")
    unregisterScriptObserver(self, "msg.notify.keyBack.Clicked")
	unregisterScriptObserver(self, "AtlantisBossRaid_PlaySkill")
    unregisterScriptObserver(self, "RaidSystem_onlyBoss")
    unregisterScriptObserver(self, "RaidSystem_addMonster")


	gNotifierCenter:ignore("MSG_CHANGE_STAGE", self.changeStage, self) 
	gNotifierCenter:ignore("MSG_UPDATE_HEADIMAGE", self.updateAtkHead, self) 
	gNotifierCenter:ignore("MSG_VIVE_CURSE", self.viewCurse, self) 
	gNotifierCenter:ignore("MSG_CLEAN_SKILLGROUP", self.cleanSkillGroup, self) 

    BattleUtils.moveScene()
end

--索敌
function AtlantisBossRaidBattleView:onSearchBossClick()
	self.BattleBottomAttackPanel:hideAttackEffect()
	local data = self.tileMap:searchMonsterAndBoss()
	if data ~= nil then
		self.tileMap:gotoTile(data.data.x, data.data.y)
	end
end

function AtlantisBossRaidBattleView:onLeaveClick()
	-- self:call("closeSelf") --测试代码
	-- return --测试代码
	self.ctl:tryLeaveBattle()
end

function AtlantisBossRaidBattleView:onControlButtonExit()
	-- self:call("closeSelf") --测试代码
	-- return --测试代码
	-- local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById("53590381")

	-- if  config  then 

    --     local stageImage = config.stageImage
    --     local stageText = config.stageText

    --     if stageImage and stageText  then 
    --          local param = {}
    --          param.stageImage = stageImage
    --          param.stageText = stageText
    --          gNotifierCenter:trigger("MSG_CHANGE_STAGE",param)
    --      end 
    -- end 
	--gNotifierCenter:trigger("MSG_CLEAN_SKILLGROUP") --测试代码 后续要删除
 	self.ctl:tryLeaveBattle(function() 
		self.tileMap:onExit()
	end )
end

--当安卓玩家点击返回键的时候，提示是否退出战斗
function AtlantisBossRaidBattleView:onAndroidKeyBack()
	-- self.ctl:tryLeaveBattle()
end


function AtlantisBossRaidBattleView:closeSelfView()
	self:call("closeSelf")
end

--出战
function AtlantisBossRaidBattleView:onAttackClick()
	local xy = self.tileMap:searchRandomEmptyTileWithType( "2" )
	self.tileMap:gotoTile(tonumber(xy[1]), tonumber(xy[2]))
	self.tileMap:showMenuWithPoint(xy[1], xy[2])
end

--遭到攻击
function AtlantisBossRaidBattleView:onSelfBeAttack()
	--收到了攻击预警消息，检测当前攻击范围是否和玩家自身位置重合
	local data = RaidSystem.getInstance().skillWarningData
	if data.skillType ~= "2" then return end

	local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(data.skillId)
	local dtime = tonumber(data.cdEndTime)/1000 - getTimeStamp() - tonumber( config.warning_cd or 1 )
	self:stopAllActions()
	self:runAction(utils.getDelayAction(dtime, function (  )
		local animTime =  tonumber( config.warning_cd or 1)
		local sdata = RaidSystem.getInstance().skillWarningData
		-- ----dump("开始播放预警动画")
		for _, v in pairs(sdata.targetPoints) do
			local atlasfile = "sk_yujingkuang_face.atlas"
			local jsonfile = "sk_yujingkuang_face.json"
			local beAttackSelfEffect = utils.createSpineAnimation(atlasfile, jsonfile)
			if beAttackSelfEffect then
				local p = self.tileMap:getPointByTile(tonumber(v.x), tonumber(v.y) ,false)
				beAttackSelfEffect:setPosition( p )
				self.tileMap.groundEffect:addChild(beAttackSelfEffect)
				beAttackSelfEffect:setAnimation(0, "animation", true)
				beAttackSelfEffect:stopAllActions()
				beAttackSelfEffect:runAction(utils.getDelayAction(animTime, function (  )
					beAttackSelfEffect:removeFromParent()
				end))
			end
		end

		local config = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(sdata.skillId)
		local cellxy = self.tileMap:findTileCellXYByUID(PlayerInfoController:getUid())
		if cellxy == nil then 
			return
		end

		local inAttackRect = false
		for _, v in pairs(data.targetPoints) do
			if tonumber(v.x) == cellxy.x and tonumber(v.y) ==cellxy.y then 
				--在攻击范围内
				inAttackRect = true
				break
			end
		end
		if inAttackRect == false then return end
        
		--这个为双头杀的警报 
		 
		-- local atlasfile = "sk_warning_face.atlas"
    	-- local jsonfile = "sk_warning_face.json"
         --这个为空罗的警报 
		 local config1 = RaidSystem.getInstance().RaidMonsterSkillConfig:getConfigById(data.skillId)
	     local atlasfile = "sk_kongluo_warning_face.atlas"
    	 local jsonfile =  "sk_kongluo_warning_face.json"
         local waringDes =  "52585151"

		 if  config1 and config1.waringinfo then 
			local info = string.split(config1.waringinfo,"|")
			atlasfile = info[1]..".atlas"
			jsonfile = info[1]..".json"
			waringDes = info[2]
		 end 
		
    	local _animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
    	if _animationObj then
    	    local size = self:getContentSize()
			_animationObj:setPosition(ccp(size.width/2, size.height/2))
			self.ui.m_guideNode:addChild( _animationObj )
    	    _animationObj:setAnimation(0, "animation", true)

			local wainStr = getLang("52585151") --52585151=请迅速迁城到其他位置否则将受到巨额伤害。

			local redLabel = cc.Label:createWithSystemFont(wainStr, "Helvetica", 22, cc.size(240.0,0))
    		redLabel:setColor(cc.c3b(255, 0, 0))
    		redLabel:setPosition(size.width/2+162, size.height/2+85)
    		redLabel:setAnchorPoint(0.5, 0.5)
    		self.ui.m_guideNode:addChild(redLabel)

			local baiLabel = cc.Label:createWithSystemFont(wainStr, "Helvetica", 22, cc.size(240.0,0))
    		baiLabel:setColor(cc.c3b(255, 255, 255))
    		baiLabel:setPosition(size.width/2+162, size.height/2+85)
    		baiLabel:setAnchorPoint(0.5, 0.5)
			baiLabel:setCascadeOpacityEnabled(true)
    		self.ui.m_guideNode:addChild(baiLabel)

    	    local animTime = tonumber( config.self_warning_cd )

			local blink = cc.Blink:create(animTime, animTime*3)
			baiLabel:runAction( blink )
			
    	    _animationObj:stopAllActions()
    	    _animationObj:runAction(utils.getDelayAction(animTime, function (  )
    	        _animationObj:removeFromParent()
				redLabel:removeFromParent()
				baiLabel:stopAllActions()
				baiLabel:removeFromParent()
    	    end))
    	end

	end))
end

function AtlantisBossRaidBattleView:onShowArmyNum()
	self.ctl:showArmyNum()
end

function AtlantisBossRaidBattleView:onShowArmyLevel()
	self.ctl:showArmyLevel()
end

--战斗结束
function AtlantisBossRaidBattleView:onOver()
	self.tileMap:onExit()
	self:call("closeSelf")
end

function AtlantisBossRaidBattleView:onTouchBegan(x, y)
	return true
end


function AtlantisBossRaidBattleView:onTouchMoved(x, y)

end

function AtlantisBossRaidBattleView:onTouchEnded(x, y)

end

function AtlantisBossRaidBattleView:kong1()

end

function AtlantisBossRaidBattleView:kong2()

end

return AtlantisBossRaidBattleView