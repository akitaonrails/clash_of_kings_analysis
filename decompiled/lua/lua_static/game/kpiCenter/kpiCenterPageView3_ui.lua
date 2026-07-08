----------------------------
-- Author: Elex
-- Date: 2025-04-07 Monday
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
local kpiCenterPageView3_ui = class("kpiCenterPageView3_ui")

--#ui propertys


--#function
function kpiCenterPageView3_ui:create(owner, viewType, paramTable)
	local ret = kpiCenterPageView3_ui.new()
	CustomUtility:LoadUi("kpiCenterPageView3.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function kpiCenterPageView3_ui:initLang()
end

function kpiCenterPageView3_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function kpiCenterPageView3_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return kpiCenterPageView3_ui

