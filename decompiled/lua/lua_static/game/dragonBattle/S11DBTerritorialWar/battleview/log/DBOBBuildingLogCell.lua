--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        ob详情建筑日志面板 cell                                 *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBOBBuildingLogCell = class("DBOBBuildingLogCell", function ()
	return cc.Layer:create()
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBOBBuildingLogCell:create()
	local view = DBOBBuildingLogCell.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.log.DBOBBuildingLogCell_ui"):create(view, 0)
	return view
end

function DBOBBuildingLogCell:refreshCell(info, idx)
    self.data = info
	
    self.redAID = GlobalData:call("shared"):getProperty("obAId2")	-- 52525289=混沌阵营
	local str = ""
	local config    = DBTerritorialWarController.getInstance():getBuildingConfig( info.buildingId )
	if not config then return end
	local pointType = tonumber(config.pointType)
	if not (pointType == WorldCityType.DB_TERRITORIAL_WAR_DESERT_HAND or pointType == WorldCityType.DB_TERRITORIAL_WAR_EYE_OF_TIME) then
		return
	end

	local timeStr = getDateTime(info.time,"%H:%M")
	local campStr = info.aid ~= self.redAID and getLang("52525290") or getLang("52525289")
	if pointType == WorldCityType.DB_TERRITORIAL_WAR_EYE_OF_TIME then
		-- params使用id-坐标;被使用id-坐标
		if #info.params >= 6 then 
			local buildName = getLang(config.name) .. " (" .. info.params[2] .. "," .. info.params[3] .. "）"
			local opeConfig    = DBTerritorialWarController.getInstance():getBuildingConfig( info.params[4] )
			local oPbuildName = opeConfig and getLang(opeConfig.name) or ""
			oPbuildName = oPbuildName .. " (" .. info.params[5] .. "," .. info.params[6] .. "）"
			str =  getLang(info.lang, timeStr..campStr, buildName, oPbuildName)
		end
	elseif pointType == WorldCityType.DB_TERRITORIAL_WAR_DESERT_HAND then
		if #info.params >= 4 then 
			local buildName = getLang(config.name) .. " (" .. info.params[2] .. "," .. info.params[3] .. "）"
			local directionStr = ""
			if info.params[3] then  --沙漠之手 当前朝向 1 东 2 西
				directionStr = info.params[3] == "1" and getLang("360804") or getLang("360805")
			end
			str =  getLang(info.lang, timeStr..campStr, buildName, directionStr)
		end
	end
	self.ui.m_log:setString(str)
end

return DBOBBuildingLogCell