----------------------------
-- Author: Elex
-- Date: 2021-09-10 Friday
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
local SuperCampDetailViewNew_ui = class("SuperCampDetailViewNew_ui")

--#ui propertys


--#function
function SuperCampDetailViewNew_ui:create(owner, viewType, paramTable)
	local ret = SuperCampDetailViewNew_ui.new()
	CustomUtility:DoRes(509, true)
	CustomUtility:LoadUi("CampDetailViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SuperCampDetailViewNew_ui:initLang()
	LabelSmoker:setText(self.m_recoverTimeLabel, "650257")
	LabelSmoker:setText(self.m_lb1, "671419")
	LabelSmoker:setText(self.m_lb2, "671420")
	LabelSmoker:setText(self.m_lb3, "671421")
	LabelSmoker:setText(self.m_lbNum1, "52034806")
	LabelSmoker:setText(self.m_lbNum2, "52034806")
	LabelSmoker:setText(self.m_lbNum3, "52034806")
	ButtonSmoker:setText(self.m_restraint, "683058")
end

function SuperCampDetailViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SuperCampDetailViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SuperCampDetailViewNew_ui:onClickRestraint(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRestraint", pSender, event)
end

return SuperCampDetailViewNew_ui

