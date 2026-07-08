----------------------------
-- Author: Elex
-- Date: 2020-07-15 Wednesday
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
local RallyQuickMarchView_ui = class("RallyQuickMarchView_ui")

--#ui propertys


--#function
function RallyQuickMarchView_ui:create(owner, viewType, paramTable)
	local ret = RallyQuickMarchView_ui.new()
	CustomUtility:LoadUi("RallyQuickMarchView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RallyQuickMarchView_ui:initLang()
	LabelSmoker:setText(self.m_tips1, "52013830")
	LabelSmoker:setText(self.m_tips2, "52013831")
	LabelSmoker:setText(self.m_tips3, "4200004")
	ButtonSmoker:setText(self.m_btnCancel1, "52013832")
	ButtonSmoker:setText(self.m_btnNext1, "52013833")
end

function RallyQuickMarchView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RallyQuickMarchView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RallyQuickMarchView_ui:onClickCancel1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel1", pSender, event)
end

function RallyQuickMarchView_ui:onClickNext1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNext1", pSender, event)
end

return RallyQuickMarchView_ui

