----------------------------
-- Author: Elex
-- Date: 2025-08-25 Monday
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
local DBS13RepairDetailView_ui = class("DBS13RepairDetailView_ui")

--#ui propertys


--#function
function DBS13RepairDetailView_ui:create(owner, viewType, paramTable)
	local ret = DBS13RepairDetailView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DBS13RepairDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DBS13RepairDetailView_ui:initLang()
	LabelSmoker:setText(self.m_stateLabel, "52247009")
	LabelSmoker:setText(self.m_lbBuildTxt, "165040")
	LabelSmoker:setText(self.m_lbRepairTimeTxt, "53139804")
end

function DBS13RepairDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBS13RepairDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DBS13RepairDetailView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DBS13RepairDetailView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return DBS13RepairDetailView_ui

