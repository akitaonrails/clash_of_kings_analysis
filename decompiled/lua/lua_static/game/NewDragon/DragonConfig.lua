--[[
	龙配置
	2018.5.14	Awen
]]

DragonConfig = DragonConfig or {}

-- 初始化配置
function DragonConfig:initConfig( )
	-- Dprint('DragonConfig:initConfig')
	local data = CCCommonUtilsForLua:getGroupByKey("dragon_base")
	
	if data then
		-- 检查是否测试服
		local isTestServer = false
		local serverType = GlobalData:call("shared"):getProperty("serverType")
		if serverType then 
			isTestServer = (serverType == ServerType.SERVER_TEST or 				-- 测试服
							serverType == ServerType.SERVER_INNER_TEST or			-- 内网测试服
							serverType == ServerType.SERVER_BATTLE_FIELD_TEST or	-- 远古战场测试服
							serverType == ServerType.SERVER_DRAGON_BATTLE_TEST or	-- 巨龙战役测试服
							serverType == ServerType.SERVER_DRAGON_PLAYOFF_TEST or	-- 巨龙季后赛测试服
							serverType == ServerType.SERVER_NEUTRAL_LAND_TEST or	-- 中立地带测试服
							serverType == ServerType.SERVER_ARENA_TEST or			-- 竞技场测试服
							serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL_TEST or	--巨龙战役全球对抗赛服务器
							serverType == ServerType.SERVER_DESPOT_TEST or			-- 霸王争夺测试服
							serverType == ServerType.SERVER_EMPIRE_TEST  or     	-- 帝王争夺测试服
                            serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR_TEST or   --巨龙领土战服务器测试
							serverType == ServerType.SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR_TEST) 	--巨龙领土战季后赛测试服
		end

		-- 获取游戏服ID
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local serverId = tonumber(playerInfo:getProperty("selfServerId")) or 0
		-- Dprint('DragonConfig:initConfig isTestServer', isTestServer, serverId)

		self.config = {}

		for k,v in pairs(data) do
			-- 获取服务id配置
			local serverConfig = v.newtalent_open_server
			if isTestServer then
				serverConfig = v.newtalent_open_server_test
			end
			-- Dprint('DragonConfig:initConfig serverConfig', serverConfig)
			local switch = false
			if serverConfig == 'all' then
				switch = true
			else
				-- 判断当前服是否在配置列表里
				local serverList = string.split(serverConfig, ';')
				if serverList then
					for k,v in pairs(serverList) do
						local serverItemList = string.split(v, '-')
						if serverItemList and #serverItemList >= 2 then
							if serverId >= tonumber(serverItemList[1]) and serverId <= tonumber(serverItemList[2]) then
								switch = true
								break
							end
						else
							if serverId == tonumber(v) then
								switch = true
								break
							end
						end
					end
				end
			end

			if switch then
				self.config[v.id] = {switch=true, unlock_level=tonumber(v.upgrade_unlock_level), unlock_resource=v.upgrade_unlock_resource, unlock_items=v.upgrade_unlock_items}
			else
				self.config[v.id] = {switch=false, unlock_level=tonumber(v.upgrade_unlock_level)}
			end
		end
		-- dump(self.config, 'DragonConfig:initConfig')
	end
end

-- 判断龙是否打开进阶
function DragonConfig:isUpgradeOpen( dragonId, level )
	-- Dprint('DragonConfig:isUpgradeOpen', dragonId, level)
	if dragonId == nil or level == nil then
		return false
	end
	-- 总开关
	if CCCommonUtilsForLua:isFunOpenByKey('dragon_upgrade_switch') then
		if self.config == nil then
			self:initConfig()
		end

		if self.config[dragonId] then
			dragonId = tostring(dragonId)
			level = tonumber(level) or 0
			-- Dprint('DragonConfig:isUpgradeOpen', dragonId, level, self.config[dragonId].switch, self.config[dragonId].unlock_level)
			return self.config[dragonId].switch and self.config[dragonId].unlock_level <= level
		else
			-- Dprint('【error】DragonConfig:isUpgradeOpen can not find: ', dragonId)
		end
	end

	return false
end

-- 获得进阶配置
function DragonConfig:getConfig( dragonId )
	-- Dprint('DragonConfig:getConfig', dragonId)
	if dragonId == nil then
		return nil
	end
	-- 总开关
	if CCCommonUtilsForLua:isFunOpenByKey('dragon_upgrade_switch') then
		if self.config == nil then
			self:initConfig()
		end

		if self.config[dragonId] and self.config[dragonId].switch then
			return self.config[dragonId]
		end
	end

	return nil
end

-- 获取当前是否有龙可进阶
function DragonConfig:hasDragonAdvance(  )
	local uuidTbl = DragonController:call("getDragonTotalUuid")
    for i=1,#uuidTbl do
        local dragonInfo = DragonController:call("getDragonInfoByUuid", uuidTbl[i])
        if dragonInfo ~= nil then
            local baseId = dragonInfo:call("getBaseId")
            local level = dragonInfo:call("getLevel")
            -- Dprint('DragonConfig:hasDragonAdvance baseIdbaseId', baseId, level)
            if self:isUpgradeOpen(baseId, level) then
            	local dragonStage = dragonInfo:call("getGrade")             --当前阶
        		local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶
            	--Dprint('DragonConfig:hasDragonAdvance', dragonStage, dragonMaxGrade)
            	if (dragonStage<dragonMaxGrade) then
            		return true
            	end
            end
        end
    end
	return false
end

-- 
function DragonConfig:onDragonConfig( newKey, data )
	-- Dprint('DragonConfig:onDragonConfig', newKey)

	if newKey=='hasDragonAdvance' then
		local result = self:hasDragonAdvance()
		-- Dprint('DragonConfig:onDragonConfig result', result)
        data:setObject(CCBool:create(result), "state")
        return
    end
end


return DragonConfig
