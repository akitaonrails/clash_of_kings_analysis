----------------------------
-- Author: Elex
-- Date: 2026-05-28 Thursday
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
local DragonFireAllianceSupportCell_ui = class("DragonFireAllianceSupportCell_ui")

--#ui propertys


--#function
function DragonFireAllianceSupportCell_ui:create(owner, viewType, paramTable)
	local ret = DragonFireAllianceSupportCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DragonFireAllianceSupportCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonFireAllianceSupportCell_ui:initLang()
end

function DragonFireAllianceSupportCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonFireAllianceSupportCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonFireAllianceSupportCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return DragonFireAllianceSupportCell_ui

