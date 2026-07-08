----------------------------
-- Author: Elex
-- Date: 2022-12-05 Monday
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
local FactionKingdomStoreView_ui = class("FactionKingdomStoreView_ui")

--#ui propertys


--#function
function FactionKingdomStoreView_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomStoreView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionKingdomStoreView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomStoreView_ui:initLang()
end

function FactionKingdomStoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomStoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FactionKingdomStoreView_ui

