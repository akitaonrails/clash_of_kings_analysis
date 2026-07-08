----------------------------
-- Author: Elex
-- Date: 2025-10-27 Monday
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
local kpiCenterMainView_ui = class("kpiCenterMainView_ui")

--#ui propertys


--#function
function kpiCenterMainView_ui:create(owner, viewType, paramTable)
	local ret = kpiCenterMainView_ui.new()
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("kpiCenterMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function kpiCenterMainView_ui:initLang()
end

function kpiCenterMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function kpiCenterMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function kpiCenterMainView_ui:onPageBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPageBtn1Click", pSender, event)
end

function kpiCenterMainView_ui:onPageBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPageBtn2Click", pSender, event)
end

function kpiCenterMainView_ui:onPageBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPageBtn3Click", pSender, event)
end

return kpiCenterMainView_ui

