----------------------------
-- Author: Elex
-- Date: 2018-05-07 Monday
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
local PermitViewForEU_ui = class("PermitViewForEU_ui")

--#ui propertys


--#function
function PermitViewForEU_ui:create(owner, viewType, paramTable)
	local ret = PermitViewForEU_ui.new()
	CustomUtility:LoadUi("PermitViewForEU.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PermitViewForEU_ui:initLang()
end

function PermitViewForEU_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PermitViewForEU_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PermitViewForEU_ui:onBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn3Click", pSender, event)
end

function PermitViewForEU_ui:onBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn2Click", pSender, event)
end

function PermitViewForEU_ui:onBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn1Click", pSender, event)
end

return PermitViewForEU_ui

