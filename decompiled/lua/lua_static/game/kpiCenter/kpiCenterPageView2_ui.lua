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
local kpiCenterPageView2_ui = class("kpiCenterPageView2_ui")

--#ui propertys


--#function
function kpiCenterPageView2_ui:create(owner, viewType, paramTable)
	local ret = kpiCenterPageView2_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("kpiCenterPageView2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function kpiCenterPageView2_ui:initLang()
end

function kpiCenterPageView2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function kpiCenterPageView2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function kpiCenterPageView2_ui:onTypeBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTypeBtn1Click", pSender, event)
end

function kpiCenterPageView2_ui:onTypeBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTypeBtn2Click", pSender, event)
end

return kpiCenterPageView2_ui

