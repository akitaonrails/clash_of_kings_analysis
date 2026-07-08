-- s8荣耀排行界面
local DragonBattleS8GloryRankView = class("DragonBattleS8GloryRankView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS8GloryRankView.__index = DragonBattleS8GloryRankView

function DragonBattleS8GloryRankView:create()
	local view = DragonBattleS8GloryRankView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8GloryRankView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonBattleS8GloryRankView:initView()
	CCLoadSprite:doResourceByCommonIndex(7, true)
	CCLoadSprite:doResourceByCommonIndex(204, true)
	CCLoadSprite:doResourceByCommonIndex(504, true)
	CCLoadSprite:doResourceByCommonIndex(11, true)
	CCLoadSprite:doResourceByCommonIndex(205, true)
		
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self:setView()
	
	return true
end

function DragonBattleS8GloryRankView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateView, "MsgDragonBattleS8UpdateRankView")
end

function DragonBattleS8GloryRankView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleS8UpdateRankView")
	self.dbs8Ctrl:resetGloryRankConfig()
end

function DragonBattleS8GloryRankView:updateView()
	self.ui.m_nodeGlory:setVisible(true)
    -- self.ui.m_aTitleTxt:setString(getLang("140070",""))
	-- self.ui.m_aRankTxt:setString(getLang("140071",""))

	local selfRankInfo = self.dbs8Ctrl:getSelfGloryRankData()
	local rankNum = table.isNilOrEmpty(selfRankInfo) == false and atoi(selfRankInfo.rankNum) or -1
	
	local rankDesc = ""
	local temp = ""
	local name = selfRankInfo and selfRankInfo.name or ""
	local icon = ""
	local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
	if rankNum ~= -1 then
		local rankName = ""
		local gloryRankCfgData = self.dbs8Ctrl:getGloryDataByRank(rankNum)
        if gloryRankCfgData ~= nil then
			if string.isNilOrEmpty(gloryRankCfgData.name) == false then
				rankName = "（"..  getLang(gloryRankCfgData.name) .. "）"
			end
			selfServerId = string.isNilOrEmpty(gloryRankCfgData.serverId) == false and gloryRankCfgData.serverId or selfServerId
			icon = gloryRankCfgData.icon 
		end
		rankDesc = tostring(rankNum)..rankName
		temp = string.format( "#%s ",selfServerId)
	else
		rankDesc = "10000+".."（".. getLang("140145").. "）"
		local playerInfo = GlobalData:call("shared"):getProperty('playerInfo')
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		if allianceInfo then
			name = allianceInfo:getProperty("name")
			icon = allianceInfo:getProperty("icon")
			temp = selfServerId and string.format( "#%s ", selfServerId) or ""
		end
	end
	self.ui.m_rankValue:setString(getLang("140023", rankDesc))
	if string.len(name) > 10 then
		name = CCCommonUtilsForLua:call("subStrByUtf8", name, 0, 10)
		name = name .. "..."
	end
	self.ui.m_allianceDesc:setString(temp..name) 
	self.dbs8Ctrl:setAllianceFlag(icon, self.ui.m_flagNode, 110)
end

function DragonBattleS8GloryRankView:setView()
    self.ui.m_layerTab1:removeAllChildren()
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8RankNode"):create(self.ui.m_layerTab1, 3, self)
	self.ui.m_layerTab1:addChild(view)
end

function DragonBattleS8GloryRankView:onRewardClick()
	local view = Drequire("game.dragonBattle.DragonBattleRewardView"):create()
	PopupViewController:addPopupInView(view)
end

return DragonBattleS8GloryRankView
