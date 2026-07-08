----------------------------
-- Author: Elex
-- Date: 2021-12-14 Tuesday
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
local FortressScoreDialog_ui = class("FortressScoreDialog_ui")

--#ui propertys


--#function
function FortressScoreDialog_ui:create(owner, viewType, paramTable)
	local ret = FortressScoreDialog_ui.new()
	CustomUtility:LoadUi("FortressScoreDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FortressScoreDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52246704")
	LabelSmoker:setText(self.m_labelTitle1, "165845")
	LabelSmoker:setText(self.m_labelTitle2, "52246705")
	LabelSmoker:setText(self.m_labelTitle3, "52246706")
	LabelSmoker:setText(self.m_labelTitle4, "52246708")
	LabelSmoker:setText(self.m_labelTitle5, "52246710")
end

function FortressScoreDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FortressScoreDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FortressScoreDialog_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return FortressScoreDialog_ui

