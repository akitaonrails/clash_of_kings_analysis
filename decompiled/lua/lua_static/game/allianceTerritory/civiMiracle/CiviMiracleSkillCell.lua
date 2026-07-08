local CiviMiracleSkillCell = class("CiviMiracleSkillCell",
	function()
		return cc.Layer:create()
	end
)

local SOLO_SKILL = 1
local ALLI_SKILL = 2

function CiviMiracleSkillCell:create(idx)
	local cell = CiviMiracleSkillCell.new()
	Drequire("game.allianceTerritory.civiMiracle.CiviMiracleSkillCell_ui"):create(cell)
	return cell
end

function CiviMiracleSkillCell:refreshCell(data, idx)
	self.id = data.id
	self.unlock = data.unlock
	self.skillId = data.skillId
	self.skillType = data.skillType
	self.civiManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
	self.data = data

	local skillIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_skill", tostring(self.id), "icon")
	local icon = CCLoadSprite:createSprite(skillIcon .. ".png") 
	self.ui.m_iconNode:removeAllChildren()
	self.ui.m_iconNode:addChild(icon)
	CCCommonUtilsForLua:setSpriteMaxSize(icon, 100, false)

	if self.unlock then
		CCCommonUtilsForLua:call("setSpriteGray", icon, false) 
	else
		CCCommonUtilsForLua:call("setSpriteGray", icon, true) 
	end

	--wtf
	self.ui.m_timeLabel:setVisible(false)
	
	local beSelected = self.data.selectCb(self)
	self.ui.m_selectSprite:setVisible(beSelected)
end

function CiviMiracleSkillCell:getSkillType()
	return self.skillType
end

function CiviMiracleSkillCell:getId()
	return self.id
end

function CiviMiracleSkillCell:getSkillId()
	return self.skillId
end

function CiviMiracleSkillCell:getUnlock( ... )
	return self.unlock
end

function CiviMiracleSkillCell:getUnlockByStar( ... )
	return self.data.unlockByStar
end

function CiviMiracleSkillCell:getUnlockByTalent( ... )
	return self.data.unlockByTalent
end

function CiviMiracleSkillCell:select( ... )
	self.ui.m_selectSprite:setVisible(true)
end

function CiviMiracleSkillCell:unSelect( ... )
	self.ui.m_selectSprite:setVisible(false)
end

function CiviMiracleSkillCell:onEnter( ... )
	local function updatefunc (dt) self:onEnterFrame(dt) end
    self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false))
end

function CiviMiracleSkillCell:onExit( ... )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function CiviMiracleSkillCell:onEnterFrame()
	if self.unlock == false then return end
	if self.skillType == SOLO_SKILL then
		self:updateSolo()
	else
		self:updateAlli()
	end
end

function CiviMiracleSkillCell:updateSolo( )
	local generalInfo = GlobalData:call("getSelfGeneralInfo")
	local cdinfo = GeneralManager:call("getSkillCDInfoById", self.skillId)
	if nil == generalInfo or nil == cdinfo then
		return
	end
	local gapTime = 0
	local effectTime = 0
	local nowWorldTime = GlobalData:call("getWorldTime")
	local endTime = cdinfo:getProperty("endTime")
	local effectEndTime = cdinfo:getProperty("effectEndTime")
	if effectEndTime > nowWorldTime then
		self.ui.m_timeLabel:setString(format_time(effectEndTime - nowWorldTime))
		self.ui.m_timeLabel:setColor(cc.c3b(253, 224, 121))
		self.ui.m_timeLabel:setVisible(true)
	elseif endTime > nowWorldTime then
		self.ui.m_timeLabel:setString(format_time(endTime - nowWorldTime))
		self.ui.m_timeLabel:setColor(cc.c3b(253, 224, 121))
		self.ui.m_timeLabel:setVisible(true)
	else
		self.ui.m_timeLabel:setVisible(false)
	end
end

function CiviMiracleSkillCell:updateAlli()
	if self.civiManager.allianceSkills and self.civiManager.allianceSkills[self.id] then
		local endTime = self.civiManager.allianceSkills[self.id].endTime
		local effectEndTime = self.civiManager.allianceSkills[self.id].actTime 
		local nowTime = GlobalData:call("getTimeStamp")
		if effectEndTime > nowTime then
			self.ui.m_timeLabel:setString(format_time(effectEndTime - nowTime))
			self.ui.m_timeLabel:setColor(cc.c3b(253, 224, 121))
			self.ui.m_timeLabel:setVisible(true)
		elseif endTime > nowTime then
			self.ui.m_timeLabel:setString(format_time(endTime - nowTime))
			self.ui.m_timeLabel:setColor(cc.c3b(253, 224, 121))
			self.ui.m_timeLabel:setVisible(true)
		else
			self.ui.m_timeLabel:setVisible(false)
		end
	else
		self.ui.m_timeLabel:setVisible(false)
	end	
end

return CiviMiracleSkillCell