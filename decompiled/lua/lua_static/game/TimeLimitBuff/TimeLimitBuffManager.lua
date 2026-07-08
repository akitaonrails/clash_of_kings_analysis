local TimeLimitBuffManager = class("TimeLimitBuffManager")
local managerData = {}
local xmlData = nil
local playerhasBuff = true
local playerStatusTbl = {}
local firstRequestBuffTime = 0
local changeBuffSec = 30
local nowBuffIndex = 0

local _timeLimitInstance = nil

function TimeLimitBuffManager.getInstance()
	if _timeLimitInstance == nil then
		_timeLimitInstance = TimeLimitBuffManager.new()
        guiCommonGlobal.controllerAutoPurge(_timeLimitInstance)
	end
	return _timeLimitInstance
end

function TimeLimitBuffManager.purge()
	DataController.TimeEventController:removeTimeListener("checkBuffIconShow")
	_timeLimitInstance = nil
end

function TimeLimitBuffManager:getServerBuffConfig()
	if self.xmlData == nil then
		self.xmlData =  dictToLuaTable(LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey","server_buff"))
	end
	return self.xmlData
end

function TimeLimitBuffManager:updateManagerData(  )
	local tempData = self:getServerBuffConfig()
	local managerData = {}
	for k, v in pairs(tempData) do
		local value = CCCommonUtilsForLua:call("getEffectValueByNum",math.tonumber(v.buff_effect))
		if value > 0 then
			managerData[#managerData + 1] = v
		end
	end
	self.managerData = managerData
end

function TimeLimitBuffManager:getBuffData()
	TimeLimitBuffManager:updateManagerData()
	return self.managerData
end

function TimeLimitBuffManager:checkBuffIconShow()
	local result = self:checkEnableState()
	local _icon_cfg = {iconName = "game.TimeLimitBuff.TimeLimitBuffIcon", iconType = 4, order = 2.02} --王国buff
	if result then
		UiCompoentControoller.getIconEvent():emit({icon_cfg = _icon_cfg, eventType = "create"})
	else
		UiCompoentControoller.getIconEvent():emit({icon_cfg = _icon_cfg, eventType = "destroy"})
	end
end

function TimeLimitBuffManager:startCheckServerBuff()
	self:checkBuffIconShow()
	local function callBack()
		self:checkBuffIconShow()
	end
	DataController.TimeEventController:addTimeListener({
		key = "checkBuffIconShow",
		offTime = 600,
		_callBack = callBack,
		beRepeat = 1,
	})
end

function TimeLimitBuffManager:checkEnableState(  )
	-- body
	local tempData = self:getServerBuffConfig()
	for k, v in pairs(tempData) do
		-- dump(v, "TimeLimitBuffManager:checkEnableState v is: ")
		local value = CCCommonUtilsForLua:call("getEffectValueByNum",math.tonumber(v.buff_effect))
		if value > 0 then
			 return true
		end
	end
	return false
end

function TimeLimitBuffManager:requestPlayerStatus(showIcon)
	if not isFunOpenByKey("buff_show") or isCrossServerNow() then
		return
	end
	local cmd = Drequire("game.command.PlayerBuffInfoCmd").create(function (tbl)
		self:updatePlayerStatusTbl(tbl)
	end)
	cmd:sendAndRelease()
	self.showPlayerBuffIcon = showIcon
end

function TimeLimitBuffManager:getPlayerBuffStatus()
	local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
	return playerhasBuff and not isCrossServerNow() and isFunOpenByKey("buff_show") and not isInWorld
end

function TimeLimitBuffManager:setPlayerBuffStatus(status)
	playerhasBuff = status
end

function TimeLimitBuffManager:updatePlayerStatusTbl(tbl)
	playerStatusTbl = {}
	if tbl.kingdom and tbl.kingdom.skillAry then
		local now = WorldController:call("getInstance"):call("getTime")
		for k=1, #tbl.kingdom.skillAry do
			local oneData = tbl.kingdom.skillAry[k]
			if now > atoi(oneData.st) and now <= atoi(oneData.et) then
				local buffData = self:setKingdomBuffData(oneData)
				table.insert(playerStatusTbl, #playerStatusTbl+1, buffData)
			end
		end
	end
	if tbl.territorialRepression == "1" then 
		local territorialRepressionData = self:getTerritorialRepressionData()
		table.insert(playerStatusTbl, #playerStatusTbl+1, territorialRepressionData)
	end
	if #playerStatusTbl == 0 then
		self:setPlayerBuffStatus(false)
	else
		self:setPlayerBuffStatus(true)
	end

	if self.showPlayerBuffIcon then
		local _icon_cfg = {iconName = "game.TimeLimitBuff.PlayerBuffIcon", iconType = 4, order = 2.02} --玩家buff
		if playerhasBuff then
			UiCompoentControoller.getIconEvent():emit({icon_cfg = _icon_cfg, eventType = "create"})
		else
			UiCompoentControoller.getIconEvent():emit({icon_cfg = _icon_cfg, eventType = "destroy"})
		end
	end
end

function TimeLimitBuffManager:setKingdomBuffData(oneData)
	local buffData = {type=2}
	buffData.txt1 = CCCommonUtilsForLua:call("getPropByIdGroup", "kingdomskill", oneData.id, "name")
	buffData.txt2 = CCCommonUtilsForLua:call("getPropByIdGroup", "kingdomskill", oneData.id, "tip")
	buffData.txt3 = CCCommonUtilsForLua:call("getPropByIdGroup", "kingdomskill", oneData.id, "value")
	buffData.icon = CCCommonUtilsForLua:call("getPropByIdGroup", "kingdomskill", oneData.id, "icon")
	buffData.effectType = CCCommonUtilsForLua:call("getPropByIdGroup", "kingdomskill", oneData.id, "effectType")
	buffData.effectValue = CCCommonUtilsForLua:call("getPropByIdGroup", "kingdomskill", oneData.id, "effectValue")
	if buffData.effectType == "1" then
		buffData.txt3 = string.split(buffData.effectValue, ";")[2] or ""
	end
	buffData.startTime = atoi(oneData.st)
	buffData.endTime = atoi(oneData.et)
	return buffData
end

function TimeLimitBuffManager:setFirstRequestBuffTime(time)
	firstRequestBuffTime = time
end

function TimeLimitBuffManager:getNowShowBuffInfo()
	local nowBuff = {}
	local buffTblLen = #playerStatusTbl
	if buffTblLen > 0 then
		local now = WorldController:call("getInstance"):call("getTime")
		if now > firstRequestBuffTime and firstRequestBuffTime > 0 then
			local chooseIndex = math.floor((now - firstRequestBuffTime)/(1000*changeBuffSec)) % buffTblLen + 1
			if nowBuffIndex ~= chooseIndex then
				nowBuff = playerStatusTbl[chooseIndex] or {}
				nowBuffIndex = chooseIndex
			else
				nowBuff = playerStatusTbl[nowBuffIndex] or {}
			end
		end
	end
	return nowBuff
end

function TimeLimitBuffManager:getTerritorialRepressionData()
	local data = {type=3, icon="allianceWar", txt="624919", title="624918"}
	return data
end

return TimeLimitBuffManager