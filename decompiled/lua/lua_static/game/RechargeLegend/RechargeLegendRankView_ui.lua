----------------------------
-- Author: Elex
-- Date: 2019-08-12 Monday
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
local RechargeLegendRankView_ui = class("RechargeLegendRankView_ui")

--#ui propertys


--#function
function RechargeLegendRankView_ui:create(owner, viewType, paramTable)
	local ret = RechargeLegendRankView_ui.new()
	CustomUtility:LoadUi("RechargeLegendRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RechargeLegendRankView_ui:initLang()
	LabelSmoker:setText(self.m_globalRankTitle, "9200758")
	LabelSmoker:setText(self.m_localRankTitle, "9200759")
end

function RechargeLegendRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeLegendRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeLegendRankView_ui:onClickGlobalRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGlobalRankBtn", pSender, event)
end

function RechargeLegendRankView_ui:onClickLocalRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLocalRankBtn", pSender, event)
end

return RechargeLegendRankView_ui

