----------------------------
-- Author: Elex
-- Date: 2024-01-24 Wednesday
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
local NewAllianceWarCell_ui = class("NewAllianceWarCell_ui")

--#ui propertys


--#function
function NewAllianceWarCell_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceWarCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("SBFMassWarCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceWarCell_ui:initLang()
end

function NewAllianceWarCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceWarCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAllianceWarCell_ui:onBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGo", pSender, event)
end

return NewAllianceWarCell_ui

