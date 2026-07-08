----------------------------
-- Author: Elex
-- Date: 2026-03-17 Tuesday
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
local PaoKuRandomLevelView_ui = class("PaoKuRandomLevelView_ui")

--#ui propertys


--#function
function PaoKuRandomLevelView_ui:create(owner, viewType, paramTable)
	local ret = PaoKuRandomLevelView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PaoKuRandomLevelView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PaoKuRandomLevelView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52803086")
	ButtonSmoker:setText(self.m_attackBtn, "10300004")
end

function PaoKuRandomLevelView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuRandomLevelView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PaoKuRandomLevelView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function PaoKuRandomLevelView_ui:onClickAttack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttack", pSender, event)
end

return PaoKuRandomLevelView_ui

