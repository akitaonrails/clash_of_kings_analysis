local SeaWarBossPopUp = class("SeaWarBossPopUp", 
    function()
        return PopupBaseView:create()            
    end
)

function SeaWarBossPopUp:create(cityIndex)
    local view = SeaWarBossPopUp.new()
    Drequire("game.seaWar.boss.SeaWarBossPopUp_ui"):create(view, 0)
	if view:initView(cityIndex) == false then
		return nil
	end
  	return view
end

function SeaWarBossPopUp:initView( cityIndex )
	self.touchLayer = cc.Layer:create()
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

	self.iconNodes = {self.ui.m_itemPicNode1, self.ui.m_itemPicNode2, self.ui.m_itemPicNode3, self.ui.m_itemPicNode4}
	self.itemTexts = {self.ui.m_itemText1, self.ui.m_itemText2, self.ui.m_itemText3, self.ui.m_itemText4}
	self.m_cityIndex = tonumber(cityIndex)
	self:addChild(self.touchLayer,-1)
	self:setParticle()
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if cityInfo == nil then
		return false
	end
	self.luaType = cityInfo:getProperty("luaType")
	self.ui.m_nodeHp:setVisible(self.luaType == WorldCityType.SA_KVK_BOSS)
	self.m_cityInfo = cityInfo
	self.hp = 0
	self.ui.m_btn:setEnabled(false)
	local luaMap = self.swCtrl:getPointLuaMap(cityIndex) or cityInfo:call("getLuaMap")
	self:updateView(luaMap)

	return true
end

function SeaWarBossPopUp:updateView(luaMap)
	if not table.isNilOrEmpty(luaMap) then
		self.m_bossId = luaMap.id	
		local currentHp = atoi(luaMap.hp)
		self.hp = currentHp
		local maxHp = atoi(luaMap.maxHp)
		
		maxHp = math.max(maxHp, 1)
		local proHp = currentHp / maxHp
		self.ui.m_bar:setScaleX(proHp)
		self.ui.m_hpLabel:setString(tostring(currentHp) .. "/" .. tostring(maxHp))
	
		local nameStr = CCCommonUtilsForLua:getPropByIdGroup("worldboss", self.m_bossId, "name")
		self.ui.m_nameAndLvText:setString(getLang(nameStr))
		self.usePower = atoi(luaMap.stamina)
		self.ui.m_tiliLabel:setString(self.usePower)
		local now = GlobalData:call("getTimeStamp")
		self.st = atoi(luaMap.st)
		self.et = atoi(luaMap.et)
		self.wet = atoi(luaMap.wet)
		local wea = atoi(luaMap.wea)
		if now < self.wet then
			local str = string.format("%s(%s)", getLang(nameStr), getLang("623016"))
			self.ui.m_nameAndLvText:setString(str)
			self:update()
		end

		if self.luaType ~= WorldCityType.SA_KVK_BOSS then
			if wea > 0 then
				self.ui.m_weakLabel:setString(getLang("80000331",wea))
			end
		end
		
		local wpath = cc.FileUtils:getInstance():getWritablePath()
		local dpath = wpath .. "dresource/"
		local json = dpath .. CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", luaMap.id, "monster_update") .. ".json"
		local atlas = dpath .. CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", luaMap.id, "atlas") .. ".atlas"
	
		if cc.FileUtils:getInstance():isFileExist(json) == false
			or cc.FileUtils:getInstance():isFileExist(atlas) == false then
			json = "Spine/World/rm.json"
			atlas = "World/World_3.atlas"
		end
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if self.animationObj then 
			self.animationObj:setToSetupPose()
			self.animationObj:setAnimation(0, "dj", true)
			self.animationObj:setScale(0.7)
			self.animationObj:setPositionY(-130)
			self.ui.m_iconNode:addChild(self.animationObj)
		end

		self:setRewardData(luaMap.rewardId)

		local des = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", luaMap.id, "des")
		self.ui.m_text:setString(getLang(des))
	end
end

function SeaWarBossPopUp:setRewardData(rewardId)
	local rwdData = {}
	local doRefresh = function ()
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
	XEvtTimer:getRewardById(rewardId, function(rd)
		rwdData = rd or {}
	end)

	local function callback()
		doRefresh()
    end
    performWithDelay(self, callback, 0.5)
end

function SeaWarBossPopUp:setParticle(  )
	for i=1, 4 do
		local particle1 = ParticleController:call("createParticle", string.format("UiFire_%d", i))
		self.ui.m_fireNode1:addChild(particle1)
		local particle2 = ParticleController:call("createParticle", string.format("UiFire_%d", i))
		self.ui.m_fireNode2:addChild(particle2)
	end
end

function SeaWarBossPopUp:setFightCount( params )
	local now = GlobalData:call("getTimeStamp")
	local tbl = dictToLuaTable(params)
	if tbl.saBossCount then 
		self.attackCur = atoi(tbl.saBossCount)
		self.attackMax = atoi(tbl.saBossMax)
		self.saBossEcCount = atoi(tbl.saBossEcCount)
		self.saBossEcMax = atoi(tbl.saBossEcMax)
		self.saEcItem = tbl.ecIt
		self.ui.m_btnAdd:setVisible(true)
		self.ui.m_chanceLabel:setString(getLang("2910520") .. self.attackCur)
		if now >= self.st 
			and now < self.et 
			and self.hp > 0 
			and self.attackCur >0 then
			self.ui.m_btn:setEnabled(true)
		end
	end
end

function SeaWarBossPopUp:update()
	local now = GlobalData:call("getTimeStamp")
	if self.wet and now < self.wet then
		local leftTime = CC_SECTOA(self.wet - now)
		self.ui.m_weakLabel:setString(getLang("80000332",leftTime))
	end
end

function SeaWarBossPopUp:updateTimes()
	self.attackCur = self.attackCur + 1
	self.saBossEcCount = self.saBossEcCount - 1
	self.ui.m_chanceLabel:setString(getLang("2910520") .. self.attackCur)
	local now = GlobalData:call("getTimeStamp")
	if now >= self.st 
	and now < self.et 
	and self.attackCur > 0 
	and self.hp > 0 then
		self.ui.m_btn:setEnabled(true)
	end
end

function SeaWarBossPopUp:onAttackButton(  )
	if self.attackCur and self.attackMax and self.attackCur > 0 then
        local stamina = WorldController:call("getInstance"):getProperty("currentStamine")
        if stamina >= atoi(self.usePower) then
            WorldController:call("openMarchDeploy", self.m_cityIndex, 1, 0, MarchMethodType.NationalWarBoss)
            self:call("closeSelf")
        else
			self:call("closeSelf")
            local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_STAMINA, nil, "137565")
            PopupViewController:addPopupInView(view)
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("623025"))
    end
end

function SeaWarBossPopUp:onClickAdd(  )
	local now = GlobalData:call("getTimeStamp")
	local params = {
		saEcCount = self.saBossEcCount,
		saEcMax = self.saBossEcMax,
		saEcItem = self.saEcItem,
		typeStr = "boss",
		type = 1,
		notOp = self.st > now or self.et <= now  
	}
	local view = Drequire("game.seaWar.boss.SeaWarAttactTimesGetView"):create(params)
    PopupViewController:addPopupView(view)
end

function SeaWarBossPopUp:onEnter()
	registerScriptObserver(self, self.setFightCount, "GET_WORLD_DETAIL_CMD_BACK")
	registerScriptObserver(self, self.updateTimes, "MsgSeaWarAttactTimesUpdate")
	self.entry = scheduleLuaScriptFunc(self, self.update)
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.m_cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function SeaWarBossPopUp:onExit()
	unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
	unregisterScriptObserver(self, "MsgSeaWarAttactTimesUpdate")
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function SeaWarBossPopUp:onTouchBegan( x,y )
	return true 
end
function SeaWarBossPopUp:onTouchMoved( x,y )
	
end

function SeaWarBossPopUp:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x, y) then 
		self:call("closeSelf")
	end
end

return SeaWarBossPopUp