----------------------------
-- Author: Elex
-- Date: 2025-04-02 Wednesday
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
local SuperBenefitsView_ui = class("SuperBenefitsView_ui")

--#ui propertys


--#function
function SuperBenefitsView_ui:create(owner, viewType, paramTable)
	local ret = SuperBenefitsView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SuperBenefitsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SuperBenefitsView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "176815")
end

function SuperBenefitsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SuperBenefitsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SuperBenefitsView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function SuperBenefitsView_ui:onBtnDraw(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnDraw", pSender, event)
end

function SuperBenefitsView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function SuperBenefitsView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return SuperBenefitsView_ui

