----------------------------
-- Author: Elex
-- Date: 2025-03-27 Thursday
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
local HolyTroopInfoView_ui = class("HolyTroopInfoView_ui")

--#ui propertys


--#function
function HolyTroopInfoView_ui:create(owner, viewType, paramTable)
	local ret = HolyTroopInfoView_ui.new()
	CustomUtility:LoadUi("HolyTroopInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyTroopInfoView_ui:initLang()
end

function HolyTroopInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyTroopInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyTroopInfoView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return HolyTroopInfoView_ui

