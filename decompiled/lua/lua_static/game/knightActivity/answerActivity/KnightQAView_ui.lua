----------------------------
-- Author: Elex
-- Date: 2020-06-22 Monday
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
local KnightQAView_ui = class("KnightQAView_ui")

--#ui propertys


--#function
function KnightQAView_ui:create(owner, viewType, paramTable)
	local ret = KnightQAView_ui.new()
	CustomUtility:LoadUi("KnightQAView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KnightQAView_ui:initLang()
	LabelSmoker:setText(self.m_lbEnd1, "681975")
	ButtonSmoker:setText(self.m_Btn1, "108572")
end

function KnightQAView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KnightQAView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KnightQAView_ui:onClickFaqBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFaqBtn", pSender, event)
end

function KnightQAView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function KnightQAView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return KnightQAView_ui

