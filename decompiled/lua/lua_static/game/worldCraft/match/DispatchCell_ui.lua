----------------------------
-- Author: Elex
-- Date: 2020-08-26 Wednesday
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
local DispatchCell_ui = class("DispatchCell_ui")

--#ui propertys


--#function
function DispatchCell_ui:create(owner, viewType, paramTable)
	local ret = DispatchCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("WorldCraftDispatchCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DispatchCell_ui:initLang()
	ButtonSmoker:setText(self.m_presentBtn, "110116")
end

function DispatchCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DispatchCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DispatchCell_ui:onClickPresent(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPresent", pSender, event)
end

return DispatchCell_ui

