----------------------------
-- Author: Elex
-- Date: 2026-01-12 Monday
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
local OverviewMainView_ui = class("OverviewMainView_ui")

--#ui propertys


--#function
function OverviewMainView_ui:create(owner, viewType, paramTable)
	local ret = OverviewMainView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OverviewMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OverviewMainView_ui:initLang()
	ButtonSmoker:setText(self.m_tabBtn1, "52666158")
	ButtonSmoker:setText(self.m_tabBtn2, "52666159")
	ButtonSmoker:setText(self.m_resetBtn, "111732")
	ButtonSmoker:setText(self.m_saveSetBtn, "115035")
end

function OverviewMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OverviewMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OverviewMainView_ui:onClickTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab1", pSender, event)
end

function OverviewMainView_ui:onClickTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab2", pSender, event)
end

function OverviewMainView_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function OverviewMainView_ui:onClickSaveSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSaveSet", pSender, event)
end

return OverviewMainView_ui

