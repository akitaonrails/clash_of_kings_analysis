local AllianceBossPopUp = class("AllianceBossPopUp", 
    function()
        return PopupBaseView:create()            
    end
)

function AllianceBossPopUp:create(cityIndex)
	MyPrint("AllianceBossPopUp:create")
    local view = AllianceBossPopUp.new()
    Drequire("game.allianceBoss.AllianceBossPopUp_ui"):create(view, 0)
	if view:initView(cityIndex) == false then
		return nil
	end
  	return view
end

function AllianceBossPopUp:initView( cityIndex )
	-- CCLoadSprite:call("loadDynamicResourceByName", "monster_alliance_boss_face")
	self.iconNodes = {self.ui.m_itemPicNode1, self.ui.m_itemPicNode2, self.ui.m_itemPicNode3, self.ui.m_itemPicNode4}
	self.itemTexts = {self.ui.m_itemText1, self.ui.m_itemText2, self.ui.m_itemText3, self.ui.m_itemText4}
	self.m_cityIndex = tonumber(cityIndex)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer,-1)
	
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	self:setData()
	self:setParticle()
	local cmd = Drequire("game.allianceBoss.AllianceBossFightCountCmd").create()
	cmd:send()
	return true
end

function AllianceBossPopUp:setData(  )
	local cityInfo = WorldController:call("getCityInfoByIndex", self.m_cityIndex)
	local fieldMonsterInfo = cityInfo:call("getFieldMonsterInfo")
	self.m_bossId = fieldMonsterInfo:getProperty('monsterId')
	if tonumber(self.m_bossId) >= 9053521 and tonumber(self.m_bossId) <= 9053532 then 
		CCLoadSprite:call("loadDynamicResourceByName", "monster_alliance_boss_new_face")
	else
		CCLoadSprite:call("loadDynamicResourceByName", "monster_alliance_boss_face")
	end
    if "" == self.m_bossId then
    	return -1
    end

    local currentHp = fieldMonsterInfo:getProperty('currentHp')
    if currentHp <= 0 then
    	return 0
    end

    local totalHp = fieldMonsterInfo:getProperty('totalHp')
    totalHp = math.max(totalHp, 1)
    local proHp = currentHp / totalHp
    self.ui.m_bar:setScaleX(proHp)
    self.ui.m_hpLabel:setString(tostring(currentHp) .. "/" .. tostring(totalHp))

    local nameStr = CCCommonUtilsForLua:getPropByIdGroup("alliance_boss", self.m_bossId, "name")
    self.ui.m_nameAndLvText:setString(getLang(nameStr))
    local tili = CCCommonUtilsForLua:getPropByIdGroup("alliance_boss", self.m_bossId, "power")
    self.ui.m_tiliLabel:setString(tili)
    -- if WorldController:call("getInstance"):getProperty("currentStamine") < tonumber(tili) then
    -- 	self.ui.m_btn:setEnabled(false)
    -- end

    local monsterId = CCCommonUtilsForLua:getPropByIdGroup("alliance_boss", self.m_bossId, "monsterId")
    local monsterPicStr = CCCommonUtilsForLua:getPropByIdGroup("field_monster", monsterId, "monster") .. "_bust.png"
    local monsterPic = CCLoadSprite:call("createSprite", monsterPicStr)
    self.ui.m_iconNode:addChild(monsterPic)
    self:setRewardData()
end

function AllianceBossPopUp:setRewardData(  )
	local info = AllianceBossController.getInstance():getMyAllianceBossInfoById(self.m_bossId)
	local rewardIds = info:getRewardId()
	local rewardIdTbl = string.split(rewardIds, ";")

	if #rewardIdTbl > 0 then
		local arr = GlobalData:call("getCachedRewardData", rewardIdTbl[1])
		if nil == arr then
			GlobalData:call("shared"):call("requestRewardData", rewardIdTbl[1])
		else
			local rwdData = arrayToLuaTable(arr)
			for i=1, math.min(3, #rwdData) do 
				local itemId = rwdData[i].value.id
				self.iconNodes[i]:removeAllChildren()
				CCCommonUtilsForLua:call("createGoodsIcon", tonumber(itemId), self.iconNodes[i], CCSizeMake(88, 88))
				self.itemTexts[i]:setString(getLang(CCCommonUtilsForLua:getPropById(itemId, "name")))
			end
			self.iconNodes[4]:removeAllChildren()
			local bg = CCLoadSprite:call("createSprite", "tool_5.png")
			CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 88, true)
			self.iconNodes[4]:addChild(bg)
			local icon = CCLoadSprite:call("createSprite", "MonsterAttack_4.png")
			CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 88, true)
			self.iconNodes[4]:addChild(icon)
		end
	end
end

function AllianceBossPopUp:setParticle(  )
	for i=1, 4 do
		local particle1 = ParticleController:call("createParticle", string.format("UiFire_%d", i))
		self.ui.m_fireNode1:addChild(particle1)
		local particle2 = ParticleController:call("createParticle", string.format("UiFire_%d", i))
		self.ui.m_fireNode2:addChild(particle2)
	end
end

function AllianceBossPopUp:setFightCount( params )
	local tbl = dictToLuaTable(params)
	if tbl.remainFight then 
		self.ui.m_chanceLabel:setString(getLang("2910520") .. tbl.remainFight)
		if tonumber(tbl.remainFight == 0) then 
			self.ui.m_btn:setEnabled(false)
		end
	end
end

function AllianceBossPopUp:onAttackButton(  )
	local tili = CCCommonUtilsForLua:getPropByIdGroup("alliance_boss", self.m_bossId, "power")
	if WorldController:call("getInstance"):getProperty("currentStamine") < tonumber(tili) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("137490"))
		local dict = CCDictionary:create()
		local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_STAMINA, dict, "137565")
		PopupViewController:addPopupInView(view)
		self:call("closeSelf")
	else
		local dict = CCDictionary:create()
	    dict:setObject(CCString:create("OpenBattleViewForNewAllianceBoss"), "name")
	    dict:setObject(CCString:create(self.m_cityIndex), "cityIndex")
	    LuaController:call("openPopViewInLua", dict)
		self:call("closeSelf")
	end
end

function AllianceBossPopUp:onEnter()
	registerScriptObserver(self, self.setRewardData, MSG_GET_REWARD_DETAIL_BACK)
	registerScriptObserver(self, self.setFightCount, "refresh.allianceBoss.fightCount")
end

function AllianceBossPopUp:onExit(  )
	unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
	unregisterScriptObserver(self, "refresh.allianceBoss.fightCount")
end

function AllianceBossPopUp:onTouchBegan( x,y )
	return true 
end
function AllianceBossPopUp:onTouchMoved( x,y )
	
end

function AllianceBossPopUp:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x, y) then 
		self:call("closeSelf")
	end
end

return AllianceBossPopUp