----------------------------
-- Author: Elex
-- Date: 2024-06-28 Friday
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
local KillBoxPolishTaskCell_ui = class("KillBoxPolishTaskCell_ui")

--#ui propertys


--#function
function KillBoxPolishTaskCell_ui:create(owner, viewType, paramTable)
	local ret = KillBoxPolishTaskCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KillBoxPolishTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KillBoxPolishTaskCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnGoto, "138113")
end

function KillBoxPolishTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KillBoxPolishTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KillBoxPolishTaskCell_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return KillBoxPolishTaskCell_ui

