----------------------------
-- Author: Elex
-- Date: 2026-02-05 Thursday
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
local AllianceBoxRewardCell_ui = class("AllianceBoxRewardCell_ui")

--#ui propertys


--#function
function AllianceBoxRewardCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceBoxRewardCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AllianceBoxRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceBoxRewardCell_ui:initLang()
end

function AllianceBoxRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceBoxRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceBoxRewardCell_ui:onBtnGetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetClick", pSender, event)
end

function AllianceBoxRewardCell_ui:onBtnDeleteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnDeleteClick", pSender, event)
end

return AllianceBoxRewardCell_ui

