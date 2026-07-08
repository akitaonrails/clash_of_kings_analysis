----------------------------
-- Author: Elex
-- Date: 2024-05-20 Monday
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
local SkyCampWarDetailView_ui = class("SkyCampWarDetailView_ui")

--#ui propertys


--#function
function SkyCampWarDetailView_ui:create(owner, viewType, paramTable)
	local ret = SkyCampWarDetailView_ui.new()
	CustomUtility:LoadUi("SkyCampWarDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCampWarDetailView_ui:initLang()
	LabelSmoker:setText(self.m_targetTitle, "115224")
	LabelSmoker:setText(self.m_battleTxt, "108582")
	LabelSmoker:setText(self.m_teamTitle, "115223")
	ButtonSmoker:setText(self.m_attackBtn, "115193")
	ButtonSmoker:setText(self.m_jieSanBtn, "115191")
	ButtonSmoker:setText(self.m_supportBtn, "115151")
	ButtonSmoker:setText(self.m_goHomeBtn, "115157")
end

function SkyCampWarDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCampWarDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCampWarDetailView_ui:onGoToWorld(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoToWorld", pSender, event)
end

function SkyCampWarDetailView_ui:onMoraleInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoraleInfoClick", pSender, event)
end

function SkyCampWarDetailView_ui:onSvipHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSvipHelpClick", pSender, event)
end

function SkyCampWarDetailView_ui:onAttackClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAttackClick", pSender, event)
end

function SkyCampWarDetailView_ui:jieSanAlliacne(pSender, event)
	ButtonSmoker:forwardFunction(self, "jieSanAlliacne", pSender, event)
end

function SkyCampWarDetailView_ui:onSupportClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSupportClick", pSender, event)
end

function SkyCampWarDetailView_ui:onGoHomeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoHomeClick", pSender, event)
end

return SkyCampWarDetailView_ui

