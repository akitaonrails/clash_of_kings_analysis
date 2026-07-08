----------------------------
-- Author: Elex
-- Date: 2021-12-21 Tuesday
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
local FortressResultView_ui = class("FortressResultView_ui")

--#ui propertys


--#function
function FortressResultView_ui:create(owner, viewType, paramTable)
	local ret = FortressResultView_ui.new()
	CustomUtility:LoadUi("FortressResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FortressResultView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "52022013")
	LabelSmoker:setText(self.m_lb2, "52022014")
	LabelSmoker:setText(self.m_lbBox1, "164234")
	LabelSmoker:setText(self.m_lbBox2, "164234")
	LabelSmoker:setText(self.m_lb4, "52022015")
	LabelSmoker:setText(self.m_pLabelTTF22, "169853")
end

function FortressResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FortressResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FortressResultView_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

function FortressResultView_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

function FortressResultView_ui:onClickBoxGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxGet", pSender, event)
end

function FortressResultView_ui:onClickBoxGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxGet", pSender, event)
end

function FortressResultView_ui:onClickBtnDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDetail", pSender, event)
end

return FortressResultView_ui

