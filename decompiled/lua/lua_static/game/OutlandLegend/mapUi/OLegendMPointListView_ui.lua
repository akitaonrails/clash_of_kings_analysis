----------------------------
-- Author: Elex
-- Date: 2024-12-16 Monday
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
local OLegendMPointListView_ui = class("OLegendMPointListView_ui")

--#ui propertys


--#function
function OLegendMPointListView_ui:create(owner, viewType, paramTable)
	local ret = OLegendMPointListView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("OLegendMPointListView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendMPointListView_ui:initLang()
	ButtonSmoker:setText(self.m_searchBtn, "106227")
end

function OLegendMPointListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendMPointListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendMPointListView_ui:onButtonClean(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClean", pSender, event)
end

function OLegendMPointListView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

return OLegendMPointListView_ui

