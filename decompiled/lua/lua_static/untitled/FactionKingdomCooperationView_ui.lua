----------------------------
-- Author: Elex
-- Date: 2023-07-19 Wednesday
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
local FactionKingdomCooperationView_ui = class("FactionKingdomCooperationView_ui")

--#ui propertys


--#function
function FactionKingdomCooperationView_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomCooperationView_ui.new()
	CustomUtility:LoadUi("FactionKingdomCooperationView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomCooperationView_ui:initLang()
end

function FactionKingdomCooperationView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomCooperationView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FactionKingdomCooperationView_ui

