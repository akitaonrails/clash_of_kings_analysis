----------------------------
-- Author: Elex
-- Date: 2025-08-19 Tuesday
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
local TCTroopInfoView_ui = class("TCTroopInfoView_ui")

--#ui propertys


--#function
function TCTroopInfoView_ui:create(owner, viewType, paramTable)
	local ret = TCTroopInfoView_ui.new()
	CustomUtility:LoadUi("TcTroopInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TCTroopInfoView_ui:initLang()
end

function TCTroopInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TCTroopInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TCTroopInfoView_ui

