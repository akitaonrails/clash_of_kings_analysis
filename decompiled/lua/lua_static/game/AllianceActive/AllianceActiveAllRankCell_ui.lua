----------------------------
-- Author: Elex
-- Date: 2025-05-27 Tuesday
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
local AllianceActiveAllRankCell_ui = class("AllianceActiveAllRankCell_ui")

--#ui propertys


--#function
function AllianceActiveAllRankCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceActiveAllRankCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("AllianceActiveAllRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceActiveAllRankCell_ui:initLang()
end

function AllianceActiveAllRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceActiveAllRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceActiveAllRankCell_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

return AllianceActiveAllRankCell_ui

