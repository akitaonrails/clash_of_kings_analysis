----------------------------
-- Author: Elex
-- Date: 2024-07-01 Monday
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
local KillBoxPolishCell_ui = class("KillBoxPolishCell_ui")

--#ui propertys


--#function
function KillBoxPolishCell_ui:create(owner, viewType, paramTable)
	local ret = KillBoxPolishCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KillBoxPolishCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KillBoxPolishCell_ui:initLang()
end

function KillBoxPolishCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KillBoxPolishCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KillBoxPolishCell_ui:onBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClick", pSender, event)
end

return KillBoxPolishCell_ui

