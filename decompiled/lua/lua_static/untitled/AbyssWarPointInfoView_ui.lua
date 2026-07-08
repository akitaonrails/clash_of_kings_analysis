----------------------------
-- Author: Elex
-- Date: 2026-01-21 Wednesday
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
local AbyssWarPointInfoView_ui = class("AbyssWarPointInfoView_ui")

--#ui propertys


--#function
function AbyssWarPointInfoView_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarPointInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarPointInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarPointInfoView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelButtonName, "52793114")
end

function AbyssWarPointInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarPointInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarPointInfoView_ui:onButtonInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonInfo", pSender, event)
end

function AbyssWarPointInfoView_ui:onShowEnemy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShowEnemy", pSender, event)
end

function AbyssWarPointInfoView_ui:onFight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFight", pSender, event)
end

function AbyssWarPointInfoView_ui:onJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onJump", pSender, event)
end

return AbyssWarPointInfoView_ui

