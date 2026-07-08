----------------------------
-- Author: Elex
-- Date: 2018-04-18 Wednesday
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
local allianceSignHelpCell_ui = class("allianceSignHelpCell_ui")

--#ui propertys


--#function
function allianceSignHelpCell_ui:create(owner, viewType, paramTable)
	local ret = allianceSignHelpCell_ui.new()
	CustomUtility:LoadUi("AllianceQuestPopupCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function allianceSignHelpCell_ui:initLang()
end

function allianceSignHelpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function allianceSignHelpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function allianceSignHelpCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardTableView", "game.allianceSignHelp.allianceHelpRewardsCell", 0, 3, "AllianceQuestPopupRewardsCell")
end

function allianceSignHelpCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return allianceSignHelpCell_ui

