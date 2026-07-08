----------------------------
-- Author: Elex
-- Date: 2025-04-02 Wednesday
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
local HolyLandLookOverView_ui = class("HolyLandLookOverView_ui")

--#ui propertys


--#function
function HolyLandLookOverView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandLookOverView_ui.new()
	CustomUtility:LoadUi("HolyLandLookOverView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandLookOverView_ui:initLang()
end

function HolyLandLookOverView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandLookOverView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandLookOverView_ui

