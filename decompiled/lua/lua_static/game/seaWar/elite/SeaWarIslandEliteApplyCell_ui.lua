----------------------------
-- Author: Elex
-- Date: 2022-03-24 Thursday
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
local SeaWarIslandEliteApplyCell_ui = class("SeaWarIslandEliteApplyCell_ui")

--#ui propertys


--#function
function SeaWarIslandEliteApplyCell_ui:create(owner, viewType, paramTable)
	local ret = SeaWarIslandEliteApplyCell_ui.new()
	CustomUtility:LoadUi("SeaWarIslandEliteApplyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarIslandEliteApplyCell_ui:initLang()
	ButtonSmoker:setText(self.m_confirmBtn, "103774")
	ButtonSmoker:setText(self.m_refuseBtn, "115045")
end

function SeaWarIslandEliteApplyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarIslandEliteApplyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarIslandEliteApplyCell_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function SeaWarIslandEliteApplyCell_ui:onClickRefuse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefuse", pSender, event)
end

return SeaWarIslandEliteApplyCell_ui

