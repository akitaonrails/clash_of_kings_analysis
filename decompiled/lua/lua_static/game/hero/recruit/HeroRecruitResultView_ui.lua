----------------------------
-- Author: Elex
-- Date: 2022-11-04 Friday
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
local HeroRecruitResultView_ui = class("HeroRecruitResultView_ui")

--#ui propertys


--#function
function HeroRecruitResultView_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitResultView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroRecruitResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroRecruitResultView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "683186")
	LabelSmoker:setText(self.m_labelFree, "103672")
	LabelSmoker:setText(self.m_drawTitle, "169943")
	ButtonSmoker:setText(self.m_btnHeroOk, "101274")
	ButtonSmoker:setText(self.m_btnShare, "180189")
	ButtonSmoker:setText(self.m_btnOK, "101274")
	MarqueeSmoker:setText(self.m_labelDesc, "683187")
end

function HeroRecruitResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroRecruitResultView_ui:onClickBtnHeroOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnHeroOK", pSender, event)
end

function HeroRecruitResultView_ui:onClickShareBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShareBtn", pSender, event)
end

function HeroRecruitResultView_ui:onClickBtnRecruit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRecruit", pSender, event)
end

function HeroRecruitResultView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return HeroRecruitResultView_ui

