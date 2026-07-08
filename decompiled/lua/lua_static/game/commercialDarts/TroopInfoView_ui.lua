----------------------------
-- Author: Elex
-- Date: 2019-11-22 Friday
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
local TroopInfoView_ui = class("TroopInfoView_ui")

--#ui propertys


--#function
function TroopInfoView_ui:create(owner, viewType, paramTable)
	local ret = TroopInfoView_ui.new()
	CustomUtility:LoadUi("CommercialTroopInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TroopInfoView_ui:initLang()
end

function TroopInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TroopInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TroopInfoView_ui

