----------------------------
-- Author: Elex
-- Date: 2026-06-05 Friday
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
local SevenDayDragonSpineView_ui = class("SevenDayDragonSpineView_ui")

--#ui propertys


--#function
function SevenDayDragonSpineView_ui:create(owner, viewType, paramTable)
	local ret = SevenDayDragonSpineView_ui.new()
	CustomUtility:LoadUi("SevenDayDragonSpineView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SevenDayDragonSpineView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function SevenDayDragonSpineView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenDayDragonSpineView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SevenDayDragonSpineView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return SevenDayDragonSpineView_ui

