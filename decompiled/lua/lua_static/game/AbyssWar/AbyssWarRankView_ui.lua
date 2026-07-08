----------------------------
-- Author: Elex
-- Date: 2026-01-22 Thursday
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
local AbyssWarRankView_ui = class("AbyssWarRankView_ui")

--#ui propertys


--#function
function AbyssWarRankView_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarRankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarRankView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52793109")
	LabelSmoker:setText(self.m_pLabelRank1, "52793111")
	LabelSmoker:setText(self.m_pLabelRank2, "52793112")
end

function AbyssWarRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarRankView_ui:onMPointListView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMPointListView", pSender, event)
end

function AbyssWarRankView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

function AbyssWarRankView_ui:onBackCommon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackCommon", pSender, event)
end

function AbyssWarRankView_ui:onTypeBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTypeBtn1Click", pSender, event)
end

function AbyssWarRankView_ui:onTypeBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTypeBtn2Click", pSender, event)
end

return AbyssWarRankView_ui

