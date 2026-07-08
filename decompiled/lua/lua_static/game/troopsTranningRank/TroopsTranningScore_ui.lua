----------------------------
-- Author: Elex
-- Date: 2021-07-08 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local TroopsTranningScore_ui = class("TroopsTranningScore_ui")

--#ui propertys


--#function
function TroopsTranningScore_ui:create(owner, viewType, paramTable)
	local ret = TroopsTranningScore_ui.new()
	CustomUtility:LoadUi("TroopsTranningScore.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TroopsTranningScore_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "52145711")
end

function TroopsTranningScore_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TroopsTranningScore_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TroopsTranningScore_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TroopsTranningScore_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.troopsTranningRank.TroopsTranningScoreCell", 1, 5, "TroopsTranningScoreCell")
end

function TroopsTranningScore_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TroopsTranningScore_ui

