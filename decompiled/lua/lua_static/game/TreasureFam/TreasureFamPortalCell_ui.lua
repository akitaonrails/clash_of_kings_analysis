----------------------------
-- Author: Elex
-- Date: 2018-11-20 Tuesday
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
local TreasureFamPortalCell_ui = class("TreasureFamPortalCell_ui")

--#ui propertys


--#function
function TreasureFamPortalCell_ui:create(owner, viewType, paramTable)
	local ret = TreasureFamPortalCell_ui.new()
	CustomUtility:LoadUi("TreasureFamPortalCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamPortalCell_ui:initLang()
	ButtonSmoker:setText(self.m_goButton, "105850")
end

function TreasureFamPortalCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamPortalCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamPortalCell_ui:onGoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoButtonClick", pSender, event)
end

return TreasureFamPortalCell_ui

