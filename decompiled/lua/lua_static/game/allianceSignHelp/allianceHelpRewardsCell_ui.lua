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
local allianceHelpRewardsCell_ui = class("allianceHelpRewardsCell_ui")

--#ui propertys


--#function
function allianceHelpRewardsCell_ui:create(owner, viewType, paramTable)
	local ret = allianceHelpRewardsCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("AllianceQuestPopupRewardsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function allianceHelpRewardsCell_ui:initLang()
end

function allianceHelpRewardsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function allianceHelpRewardsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return allianceHelpRewardsCell_ui

