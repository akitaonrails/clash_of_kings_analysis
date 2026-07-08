----------------------------
-- Author: Elex
-- Date: 2024-05-16 Thursday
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
local SBFEDetailView_ui = class("SBFEDetailView_ui")

--#ui propertys


--#function
function SBFEDetailView_ui:create(owner, viewType, paramTable)
	local ret = SBFEDetailView_ui.new()
	CustomUtility:LoadUi("SBFEDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFEDetailView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "41576037")
	LabelSmoker:setText(self.m_recoverTimeLabel, "650257")
	ButtonSmoker:setText(self.m_helpBtn, "5504336")
end

function SBFEDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFEDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFEDetailView_ui:onClickRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefresh", pSender, event)
end

function SBFEDetailView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return SBFEDetailView_ui

