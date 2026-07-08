----------------------------
-- Author: Elex
-- Date: 2026-06-17 Wednesday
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
local NewAllianceBossActView_ui = class("NewAllianceBossActView_ui")

--#ui propertys


--#function
function NewAllianceBossActView_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceBossActView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NewAllianceBossActView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceBossActView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF147, "52793274")
	LabelSmoker:setText(self.m_pLabelTTF137, "52793300")
	LabelSmoker:setText(self.m_pLabelTTF130, "52793241")
	ButtonSmoker:setText(self.m_summonBtn, "52793240")
	ButtonSmoker:setText(self.m_goToBtn, "167546")
	ButtonSmoker:setText(self.m_pControlButton136, "52793271")
end

function NewAllianceBossActView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceBossActView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAllianceBossActView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function NewAllianceBossActView_ui:onControlButton121(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton121", pSender, event)
end

function NewAllianceBossActView_ui:onSummonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSummonClick", pSender, event)
end

function NewAllianceBossActView_ui:onGoToClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoToClick", pSender, event)
end

function NewAllianceBossActView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function NewAllianceBossActView_ui:onJoinClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onJoinClick", pSender, event)
end

function NewAllianceBossActView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function NewAllianceBossActView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function NewAllianceBossActView_ui:onTrapClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTrapClick", pSender, event)
end

return NewAllianceBossActView_ui

