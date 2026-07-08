----------------------------
-- Author: Elex
-- Date: 2019-11-01 Friday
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
local AllianceDuelContributionRankCell_ui = class("AllianceDuelContributionRankCell_ui")

--#ui propertys


--#function
function AllianceDuelContributionRankCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelContributionRankCell_ui.new()
	CustomUtility:LoadUi("AllianceDuelContributionRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelContributionRankCell_ui:initLang()
end

function AllianceDuelContributionRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelContributionRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelContributionRankCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

return AllianceDuelContributionRankCell_ui

