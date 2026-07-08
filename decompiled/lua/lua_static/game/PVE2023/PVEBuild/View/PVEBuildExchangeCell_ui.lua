----------------------------
-- Author: Elex
-- Date: 2024-03-04 Monday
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
local PVEBuildExchangeCell_ui = class("PVEBuildExchangeCell_ui")

--#ui propertys


--#function
function PVEBuildExchangeCell_ui:create(owner, viewType, paramTable)
	local ret = PVEBuildExchangeCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("PVEBuildExchangeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEBuildExchangeCell_ui:initLang()
end

function PVEBuildExchangeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuildExchangeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuildExchangeCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return PVEBuildExchangeCell_ui

