----------------------------
-- Author: Elex
-- Date: 2024-12-04 Wednesday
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
local SBFETroopInfoView_ui = class("SBFETroopInfoView_ui")

--#ui propertys


--#function
function SBFETroopInfoView_ui:create(owner, viewType, paramTable)
	local ret = SBFETroopInfoView_ui.new()
	CustomUtility:LoadUi("SBFETroopInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFETroopInfoView_ui:initLang()
end

function SBFETroopInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFETroopInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFETroopInfoView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return SBFETroopInfoView_ui

