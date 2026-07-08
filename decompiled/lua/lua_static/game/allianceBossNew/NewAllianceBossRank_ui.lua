----------------------------
-- Author: Elex
-- Date: 2026-05-22 Friday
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
local NewAllianceBossRank_ui = class("NewAllianceBossRank_ui")

--#ui propertys


--#function
function NewAllianceBossRank_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceBossRank_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NewAllianceBossRank.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceBossRank_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52793274")
	LabelSmoker:setText(self.m_pLabelTTF35, "145036")
	ButtonSmoker:setText(self.m_tab1, "52793252")
	ButtonSmoker:setText(self.m_tab2, "52793253")
end

function NewAllianceBossRank_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceBossRank_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAllianceBossRank_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function NewAllianceBossRank_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function NewAllianceBossRank_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

return NewAllianceBossRank_ui

