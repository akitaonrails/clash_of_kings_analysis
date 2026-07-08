local WorldBossComingAniController = class("WorldBossComingAniController")

local WORLDBOSS_ACT_ID = "57337"
local WORLDBOSS_TYPE = 16
local WORLDBOSS_ACT_ID_ELITE = "57338"
local WORLDBOSS_TYPE_ELITE = 17
local WORLDBOSS_SHADOW_DRAGON = 18
local WORLDBOSS_MONET = 19
local WORLDBOSS_TYPE_ELITE2 = 20

_WorldBossComingAniController_Instance = nil
function WorldBossComingAniController.getInstance()
	if not _WorldBossComingAniController_Instance then
		_WorldBossComingAniController_Instance = WorldBossComingAniController.new()
		guiCommonGlobal.controllerAutoPurge(_WorldBossComingAniController_Instance)
	end
	return _WorldBossComingAniController_Instance
end

function WorldBossComingAniController:purge()
	if _WorldBossComingAniController_Instance then
		_WorldBossComingAniController_Instance = nil
	end
end

function WorldBossComingAniController:ctor()
	self.beShowIcon = false
	-- self:startRequestBossInfo()
end

function WorldBossComingAniController:getBossActId(type)
    return WORLDBOSS_ACT_ID
end

function WorldBossComingAniController:getBossType()
    return WORLDBOSS_TYPE
end

function WorldBossComingAniController:getEliteBossActId(type)
    return WORLDBOSS_ACT_ID_ELITE
end

function WorldBossComingAniController:getEliteBossType()
    return WORLDBOSS_TYPE_ELITE
end

function WorldBossComingAniController:getShadowDragonType()
    return WORLDBOSS_SHADOW_DRAGON
end

function WorldBossComingAniController:getMonetType()
	return WORLDBOSS_MONET
end

function WorldBossComingAniController:getBossInfo()
	local arr = {
		{1, self:getBossType()},
		{1, self:getEliteBossType()},
		{2, self:getBossActId()},
		{2, self:getEliteBossActId()},
	}
	for _, v in ipairs(arr) do
		local ret = nil
		if v[1] == 1 then
			ret = self:getBossInfoByType(v[2])
		else
			ret = self:getBossInfoByActId(v[2])
		end
		if self:checkBossAliveOrWillAlive(ret) then
			return ret
		end
	end
end

function WorldBossComingAniController:getBossInfoByType(type)
	local boss = WorldBossController:call("getBossInfoByType", type)
	if boss then
		local bossInfo = boss:getProperty("m_bossInfo")
		if bossInfo then
			local ret = {
				bossType = type,
				state = tonumber(bossInfo:getProperty("m_BossState")),
                positionindex = tonumber(bossInfo:getProperty("m_BossIndex")),
				startTime = tonumber(bossInfo:getProperty("m_BossStartTime")),
				endTime = tonumber(bossInfo:getProperty("m_BossEndTime")),
			}
			-- dump(ret, "WorldBossComingAniController:getBossInfoByType:"..tostring(type))
			return ret
		end
	end
end

function WorldBossComingAniController:getBossInfoByActId(actId)
	local ret = nil
	local obj = ActivityController:call("getActObj", actId)
	if obj then
		ret = {
			bossActId = actId,
			state = -1,
			startTime = tonumber(obj:getProperty("startTime") or 0) * 1000,
			-- startTime = getTimeStamp() * 1000 + 5 * 60 * 1000,
			endTime = tonumber(obj:getProperty("endTime") or 0) * 1000,
		}
		-- dump(ret, "WorldBossComingAniController:getBossInfoByActId:"..tostring(actId))
		return ret
	end
end

function WorldBossComingAniController:checkBossAliveOrWillAlive(bossInfo)
	if bossInfo then
		if bossInfo.state == 1 or bossInfo.state == 2 then
			return true
		elseif bossInfo.startTime and bossInfo.startTime > 0 then
			local now = LuaController:call("getWorldTime") -- getTimeStamp()
			if now < bossInfo.startTime / 1000 and now + 1800 >= bossInfo.startTime / 1000 then
				return true
			end
		end
	end
	return false
end

function WorldBossComingAniController:startRequestBossInfo()
	WorldBossController:call("StartGetBossInfo", self:getBossType())
	WorldBossController:call("StartGetBossInfo", self:getEliteBossType())
    WorldBossController:call("StartGetBossInfo", self:getShadowDragonType())
	WorldBossController:call("StartGetBossInfo", self:getMonetType())
	WorldBossController:call("StartGetBossInfo", WORLDBOSS_TYPE_ELITE2)
end

function WorldBossComingAniController:isInSelfServer()
	if isCrossServerNow() then
		return false
	else
		local serverType = GlobalData:call("shared"):getProperty("serverType")
		if not GlobalData:call("shared"):getProperty("playerInfo"):call("isInSelfServer")
			or GlobalData:call("shared"):getProperty("isDragonWarmUp")
			or serverType == ServerType.SERVER_BATTLE_FIELD 
			or serverType == ServerType.SERVER_DRAGON_BATTLE 
			or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL 
			or serverType == ServerType.SERVER_DESPOT 
			or serverType == ServerType.SERVER_EMPIRE then
			--非本服，直接返回
			return false
		end
		return true
	end
end

-- 获取玩家icon显示设置
function WorldBossComingAniController:getIconUserSetting()
    local isOn = UserSettingController.getUserSettingByKey("world_boss_ui_icon")
    return isOn
end

function WorldBossComingAniController:showBossComingIcon()
	if self.beShowIcon == false then
        local _icon_cfg = { iconName = "game.UIComponent.WorldBossComingIcon", iconType = 5 }
		UiCompoentControoller.getIconEvent():emit({icon_cfg = _icon_cfg, eventType = "create"})
		self.beShowIcon = true
	end
end

return WorldBossComingAniController
