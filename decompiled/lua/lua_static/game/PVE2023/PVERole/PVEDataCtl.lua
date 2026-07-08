
local PVEDataCtl = class("PVEDataCtl")

function PVEDataCtl:ctor()
    CC_SYNTHESIZE(self, "curToops", "CurToops", 0)
    CC_SYNTHESIZE(self, "hurtToops", "HurtToops", 0)
    CC_SYNTHESIZE(self, "deadToops", "DeadToops", 0)
	CC_SYNTHESIZE(self, "maxToops", "MaxToops", 0)
	CC_SYNTHESIZE(self, "exp", "Exp", 0)
    CC_SYNTHESIZE(self, "armyType", "ArmyType", 0)
    CC_SYNTHESIZE(self, "level", "Level", 0)
	CC_SYNTHESIZE(self, "actionForce", "ActionForce", 0)
    CC_SYNTHESIZE(self, "attack", "Attack", 0)
    CC_SYNTHESIZE(self, "defense", "Defense", 0)
	CC_SYNTHESIZE(self, "power", "Power", 0)
    CC_SYNTHESIZE(self, "talent", "Talent", 0)
	CC_SYNTHESIZE(self, "armyId", "ArmyId", 0)
	CC_SYNTHESIZE(self, "maxActionForce", "MaxActionForce", 0)
	CC_SYNTHESIZE(self, "maxExp", "MaxExp", 0)
	CC_SYNTHESIZE(self, "changeSoldierCount", "ChangeSoldierCount", 0)
	CC_SYNTHESIZE(self, "openSize", "OpenSize", 0)
	CC_SYNTHESIZE(self, "nextForeTime", "NextForeTime", 0)
	self:init()
end

function PVEDataCtl:init()
	self.curToops = 0
	self.hurtToops = 0
	self.deadToops = 0
	self.maxToops = 0
	self.exp = 0
	self.level = 0
	self.actionForce = 0
	self.attack = 0
	self.defense = 0
	self.power = 0
	self.talent = 0
	self.armyId = 0
	self.maxActionForce = 0
	self.maxExp = 0
	self.changeSoldierCount = 0
	self.tmpTalentAdd = {atk=0,def=0,hp=0}
	self.openSize = 0
	self.pveEffectMap = {}
	self.nextForeTime = 0
end

function PVEDataCtl:purge()
	self:init()
end

function PVEDataCtl:fireCommonEvent(newKey, dict)
    if newKey == "initPVEData" then
        self:initPVEData(dict)
    end
end

function PVEDataCtl:initPVEData(dict)
	local pveData = dict:objectForKey("pveData")
	if pveData then
		local tbl = dictToLuaTable(pveData)
		self.curToops = atoi(tbl.curToops)
		self.hurtToops = atoi(tbl.hurtToops)
		self.maxToops = atoi(tbl.maxToops)
		self.deadToops = atoi(tbl.deadToops)
		self.exp = atoi(tbl.exp)
		self.maxExp = atoi(tbl.maxExp)
		self.level = atoi(tbl.level)
		self.actionForce = atoi(tbl.actionForce)
		self.attack = atoi(tbl.attack)
		self.defense = atoi(tbl.defense)
		self.power = atoi(tbl.power)
		self.talent = atoi(tbl.talent)
		self.armyId = atoi(tbl.armyId)
		self.user_99 = atoi(tbl.user_99) --复活点数
		self.user_100 = atoi(tbl.user_100) --助战点数
		self.maxActionForce = atoi(tbl.maxActionForce)
		self.nextForeTime = atoi(tbl.nextForeTime)

		self:refreshConnectConfig()
	end

	local pveEffect = dict:objectForKey("effect")
	if pveEffect then
		local effectTbl = dictToLuaTable(pveEffect)
		self:updatePveUserEffect(effectTbl)
	end
end

function PVEDataCtl:refreshConnectConfig()
	local originalGameUid = CCUserDefault:sharedUserDefault():getStringForKey("original_account_game_uid", "")
	local originalPort = CCUserDefault:sharedUserDefault():getIntegerForKey("original_account_port", 0)
	local originalServerIp = CCUserDefault:sharedUserDefault():getStringForKey("original_account_ip", "")
	local originalServerZone = CCUserDefault:sharedUserDefault():getStringForKey("original_account_zone", "")
	local originAccountUuid = CCUserDefault:sharedUserDefault():getStringForKey("original_account_uuid", "")

	CCUserDefault:sharedUserDefault():setStringForKey("account_ip", originalServerIp)
	CCUserDefault:sharedUserDefault():setStringForKey("account_zone", originalServerZone)
	CCUserDefault:sharedUserDefault():setIntegerForKey("account_port", originalPort)
	CCUserDefault:sharedUserDefault():setStringForKey("game_uid", originalGameUid)
	CCUserDefault:sharedUserDefault():flush()
end

function PVEDataCtl:getPlayerInfoByCmd()
	utils.requestServer( 'pveRole.roleInfo', {}, nil, function ( tbl )
		-- dump(tbl,"pveRole.roleInfo----")
        gNotifierCenter:trigger("PVERoleInfoView:updateView", tbl)
    end ,nil)
end

function PVEDataCtl:setPlayerArmyTypeByCmd(armyId)
	local rp= {
        {"armyId",CCString:create(tostring(armyId))},
	}
	utils.requestServer( 'pveRole.roleArmyChange', rp, nil, function ( tbl )
		self.armyId = atoi(tbl.armyId)
		-- dump(tbl,"pveRole.roleArmyChange----")
		self.changeSoldierCount = self.changeSoldierCount + 1
        gNotifierCenter:trigger("PVEChooseArmyTypeView:updateView", tbl.armyId)
		gNotifierCenter:trigger("PVEUserData_Update")
		self:getPlayerInfoByCmd()
    end ,nil)
end

function PVEDataCtl:addPlayerTalent(tbl)
	local rp= {
        {"atk",CCInteger:create(tbl.atk)},
		{"def",CCInteger:create(tbl.def)},
		{"hp",CCInteger:create(tbl.hp)},
	}
	local aniParam = tbl
	utils.requestServer( 'pveRole.talent.add', rp, nil, function ( tbl )
		-- dump(tbl,"pveRole.talent.add----")
		gNotifierCenter:trigger("PVERoleInfoView:showTalentAni", aniParam)
        self:getPlayerInfoByCmd()
    end ,nil)
end

function PVEDataCtl:resetPlayerTalent()
	utils.requestServer( 'pveRole.talent.reset', nil, nil, function ( tbl )
		-- dump(tbl,"pveRole.talent.reset----")
        self:getPlayerInfoByCmd()
    end ,nil)
end

-- 救援他人界面
function PVEDataCtl:rescueOthersInfo(pointId)
	local rp= {
        {"pointId",CCInteger:create(pointId)},
	}
	utils.requestServer( 'pveRole.rescue_info', rp, nil, function ( tbl )
		-- dump(tbl,"pveRole.rescue_info----")
        gNotifierCenter:trigger("PVERoleReviveView:updateView", tbl)
    end ,nil)
end

-- 自己直接复活 界面
function PVEDataCtl:reviveSelfInfo()
	utils.requestServer( 'pveRole.revive_info', nil, nil, function ( tbl )
		-- dump(tbl,"pveRole.revive_info----")
        gNotifierCenter:trigger("PVERoleReviveView:updateView", tbl)
    end ,nil)
end

-- 自己直接复活
function PVEDataCtl:reviveSelfInstant()
	utils.requestServer( 'pveRole.revive', nil, nil, function ( tbl )
		-- dump(tbl,"pveRole.revive----")
		if tbl.flag then
			CCCommonUtilsForLua:call("flyHint", "", "", _lang("45000344"))
		end
        
    end ,nil)
end

-- 道具复活
function PVEDataCtl:reviveSelfPay()
	utils.requestServer( 'pveRole.pay_revive', nil, nil, function ( tbl )
		-- dump(tbl,"pveRole.pay_revive----")
		if tbl.flag then
			CCCommonUtilsForLua:call("flyHint", "", "", _lang("45000344"))
		end
    end ,nil)
end

-- 救援他人
function PVEDataCtl:rescueOther(pointId)
	local rp= {
        {"pointId",CCInteger:create(pointId)},
	}
	utils.requestServer( 'pveRole.rescue', rp, nil, function ( tbl )
		-- dump(tbl,"pveRole.rescue----")
		CCCommonUtilsForLua:call("flyHint", "", "", _lang("52630481"))
        if not table.isNilOrEmpty(tbl.reward) and not table.isNilOrEmpty(tbl.reward.rewardArr)then
			createTableFlyReward(tbl.reward.rewardArr)
		end
    end ,nil)
end
--查看他人信息
function PVEDataCtl:reqOtherInfo(pointId)
	local rp= {
        {"pointId",CCInteger:create(pointId)},
	}
	utils.requestServer( 'pveRole.ali_role_info', rp, nil, function ( tbl )
		  gNotifierCenter:trigger("PVEOtherRoleView:updateView", tbl)
    end ,nil, function(tbl)
		-- CCCommonUtilsForLua:call("flyHint", "", "", _lang("52630803"))
		gNotifierCenter:trigger("PVEOtherRoleView:closeUi", tbl)
	end)
end

function PVEDataCtl:getPveSoldierSetting()
	if not self.pveSoldierSetting then
		local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
		self.pveSoldierSetting = PVEMapCtl:getPVEConfig():getSettingConfig("pve_soldier")
	end
	return self.pveSoldierSetting
end

function PVEDataCtl:getPveGameItemIdKey()
	if not self.pveGameItemIdKey then
		local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
		local tmp = PVEMapCtl:getPVEConfig():getSettingConfig("pve_game_item_id_key")
		-- <ItemSpec id="53809536" name="pve_game_item_id_key" k1="user_99;36012646|user_100;36012647" k2="1"/>
		self.pveGameItemIdKey = string.splitNSep(tmp.k1, "|;")
	end
	return self.pveGameItemIdKey
end

function PVEDataCtl:getPveGameItemIdFun()
	local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
	local tmp = PVEMapCtl:getPVEConfig():getSettingConfig("pve_game_item_id_key")
	-- <ItemSpec id="53809536" name="pve_game_item_id_key" k1="user_99;36012646|user_100;36012647" k2="1"/>
	return tmp and tmp.k2 == "1"
end

function PVEDataCtl:getPveBattleUserClone()
	if not self.pveBattleUserClone then
		self.pveBattleUserClone = {}
		local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
		local tmp = PVEMapCtl:getPVEConfig():getSettingConfig("pve_battle_user_clone")
		-- <ItemSpec id="53809537" name="pve_battle_user_clone" k1="2" k2="1;3;5"/>
		local c_t = string.split(tmp.k2, ";")
		local last = 0
		for k=1, atoi(tmp.k1) do
			if c_t[k] then
				last = atoi(c_t[k])
			end
			self.pveBattleUserClone[k] = last
		end
	end
	return self.pveBattleUserClone
end

function PVEDataCtl:getNeedClonePoint(clonePlayerNum)
	local pveBattleUserClone = self:getPveBattleUserClone()
	local clonePoint = 0
	if pveBattleUserClone[clonePlayerNum+1] then
		clonePoint = pveBattleUserClone[clonePlayerNum+1]
	else
		clonePoint = pveBattleUserClone[#pveBattleUserClone]
	end
	return clonePoint
end

function PVEDataCtl:getLeftClonePoint(clonePlayerNum)
	local leftPoint = self.user_100
	local usePoint = 0
	for k=0, clonePlayerNum-1 do
		usePoint = usePoint + self:getNeedClonePoint(k)
	end

	return leftPoint-usePoint
end

function PVEDataCtl:getPveBattleUserCloneMax()
	if not self.pveBattleUserCloneMax then
		local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
		local tmp = PVEMapCtl:getPVEConfig():getSettingConfig("pve_battle_user_clone")
		self.pveBattleUserCloneMax = atoi(tmp.k1)
	end
	return self.pveBattleUserCloneMax
end

function PVEDataCtl:getLordDetailsConfig()
	if not self.lordDetailsConfig then
		local xmlData = luaXmlController:getGroupByKey("luaxml_pve_lordDetails")
		self.lordDetailsConfig = luaXmlController:getCloneLuaXml(xmlData)
	 end
	 return  self.lordDetailsConfig or {}
end

function PVEDataCtl:getPveSoldierConfig()
	if not self.pveSoldierConfig then
		self.pveSoldierConfig = luaXmlController:getGroupByKey("luaxml_pve_soldier")
	 end
	 return  self.pveSoldierConfig or {}
end

function PVEDataCtl:suggestPlayerTalent(armyId, talent)
	local pveSoldierConfig = self:getPveSoldierConfig()
	local info = table.find(pveSoldierConfig, function (cur)
		  return cur.id == tostring(armyId)
	end)
	if info and info.suggestTalent then
		local perTbl = string.split(info.suggestTalent, ";")
		self.tmpTalentAdd.atk = math.floor(atoi(perTbl[1]) * talent)
		self.tmpTalentAdd.def = math.floor(atoi(perTbl[2]) * talent)
		self.tmpTalentAdd.hp = math.floor(atoi(perTbl[3]) * talent)
		local left = talent - (self.tmpTalentAdd.atk+self.tmpTalentAdd.def+self.tmpTalentAdd.hp)
		if left > 0 then
			if perTbl[1] ~= "0" then
				self.tmpTalentAdd.atk = self.tmpTalentAdd.atk + left
			elseif perTbl[2] ~= "0" then
				self.tmpTalentAdd.def = self.tmpTalentAdd.def + left
			else
				self.tmpTalentAdd.hp = self.tmpTalentAdd.hp + left
			end
		end
		gNotifierCenter:trigger("PVERoleInfoView:refreshTalentAdd")
	end
end

function PVEDataCtl:getArmyTypeArr()
	local pveSoldierSetting = self:getPveSoldierSetting()
	local armyIdStr = pveSoldierSetting.k1
	return string.split(armyIdStr, ";")
end

function PVEDataCtl:getArmyInfoById(armyId)
	local pveSoldierConfig = self:getPveSoldierConfig()
	local info = table.find(pveSoldierConfig, function (cur)
		  return cur.id == tostring(armyId)
	end)
	return info
end

function PVEDataCtl:getArmyTypeById(armyId)
	local info = self:getArmyInfoById(armyId)
	local type = info and atoi(info.type) or 1
	return type
end

function PVEDataCtl:getRoleFightDialogArr()
	local lordDetailsConfig = self:getLordDetailsConfig()
	local r = table.findAll(lordDetailsConfig or {},function ( cur )
		return cur.role_info == "1"
	end)
	return r
end

function PVEDataCtl:getChooseArmyDes()
	local pveSoldierSetting = self:getPveSoldierSetting()
	local armyDes = pveSoldierSetting.k4
	return string.split(armyDes,"|")
end

function PVEDataCtl:getChooseArmyLevelLimt()
	local pveSoldierSetting = self:getPveSoldierSetting()
	local k2 = pveSoldierSetting.k2
	return atoi(k2)
end

function PVEDataCtl:getChooseArmyLevelTotalTimes()
	local pveSoldierSetting = self:getPveSoldierSetting()
	local k3 = pveSoldierSetting.k3
	return atoi(k3)
end

function PVEDataCtl:getArmyTagIconById(armyId)
	local info = self:getArmyInfoById(armyId)
	local tag_icon = info and info.tag_icon or "DBS10_troop_1.png"
	return tag_icon
end

function PVEDataCtl:getArmyPicById(armyId)
	local info = self:getArmyInfoById(armyId)
	local pic = info and info.pic or "PVE_role_troop_1.png"
	return pic
end

function PVEDataCtl:setAniTbl(key, add, aniTbl)
	local tmp = {key=key, add=add}
	table.insert(aniTbl, tmp)
	return aniTbl
end

function PVEDataCtl:updatePVEUserAction(tbl)
	local aniTbl = {}
	aniTbl = self:setAniTbl("action", atoi(tbl.curActionForce)-self.actionForce, aniTbl)
	self.actionForce = atoi(tbl.curActionForce)
	if tbl.nextForeTime then
		self.nextForeTime = atoi(tbl.nextForeTime)
	end
	gNotifierCenter:trigger("PVEUserData_Update", aniTbl)
end

function PVEDataCtl:updatePVEUserData(tbl)
	local aniTbl = {}
	aniTbl = self:setAniTbl("exp", atoi(tbl.addExp), aniTbl)
	aniTbl = self:setAniTbl("power", atoi(tbl.power)-self.power, aniTbl)
    if tbl.level and self.level ~=  atoi(tbl.level) then
        aniTbl = self:setAniTbl("level", atoi(tbl.level)-self.level, aniTbl)
		if atoi(tbl.level) - self.level > 0 then
			PVEDataCtl:getPlayerInfoByCmd()
		end
    end
	self.exp = atoi(tbl.exp)
	self.maxExp = atoi(tbl.maxExp)
	self.level = atoi(tbl.level)
	self.talent = atoi(tbl.talent)
	self.power = atoi(tbl.power)
	gNotifierCenter:trigger("PVEUserData_Update", aniTbl)
end

function PVEDataCtl:updatePVETroopsInfo(tbl)
	local aniTbl = {}
	aniTbl = self:setAniTbl("hp", atoi(tbl.curToops)-self.curToops, aniTbl)
	aniTbl[1].origin = atoi(tbl.origin)
	self.curToops = atoi(tbl.curToops)
	self.hurtToops = atoi(tbl.hurtToops)
	self.deadToops = atoi(tbl.deadToops)
	self.maxToops = atoi(tbl.maxToops)
	gNotifierCenter:trigger("PVEUserData_Update", aniTbl)
end

function PVEDataCtl:updatePVESelfExploreSize(tbl)
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("puid")
	if tbl.uid == myUid then
		gNotifierCenter:trigger("PVEUpdateOpenFog", {type = 1})
	end
end

function PVEDataCtl:updatePVEAllExploreSize(tbl)
	self.openSize = atoi(tbl.count)
	gNotifierCenter:trigger("PVEUpdateOpenFog", {type = 2})
end

function PVEDataCtl:updatePVEReward(tbl)

end

function PVEDataCtl:getFogOpenPercent()
	return string.format("%.2f", self.openSize*100/(500*500))
end

function PVEDataCtl:updatePVEGameItemValue(tbl)
	self.user_99 = atoi(tbl.user_99) 
	self.user_100 = atoi(tbl.user_100) 
end

function PVEDataCtl:updatePveUserEffect(tbl)
	self.pveEffectMap = tbl or {}
	gNotifierCenter:trigger("PVEUserData_Update", nil)
end

function PVEDataCtl:getEffectValueByNum(num)
	local value = 0
	if self.pveEffectMap and self.pveEffectMap[tostring(num)] then
		value = atoi(self.pveEffectMap[tostring(num)])
	end
	return value
end

function PVEDataCtl:getMaxActionForceWithEffect()
	return self.maxActionForce + self:getEffectValueByNum(6814)
end

function PVEDataCtl:getPveEffectSetting()
	if not self.pveEffectSetting then
		local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
		local tmp = PVEMapCtl:getPVEConfig():getSettingConfig("pve_effect")
		-- <ItemSpec id="53809539" name="pve_effect" k1="6816;43|6819;81"/>
		self.pveEffectSetting = string.splitNSep(tmp.k1, "|;")
	end
	return self.pveEffectSetting
end

function PVEDataCtl:isEffectActiveInBuild(num, buildType)
    local isActive = true
    local effectSetting = self:getPveEffectSetting()
    for k, v in ipairs(effectSetting) do
       if atoi(v[1]) == num then
			isActive = false
            for key=2, #v do
                if v[key] == buildType then
                    isActive = true
                    return isActive
                end
            end
       end
    end
    return isActive
end

return PVEDataCtl
