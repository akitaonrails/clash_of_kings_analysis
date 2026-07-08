----------------------------
-- Author: Elex
-- Date: 2019-03-07 Thursday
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
local CivilizationTimeLimitedView_ui = class("CivilizationTimeLimitedView_ui")

--#ui propertys


--#function
function CivilizationTimeLimitedView_ui:create(owner, viewType, paramTable)
	local ret = CivilizationTimeLimitedView_ui.new()
	CustomUtility:LoadUi("CivilizationTimeLimitedView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationTimeLimitedView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "182115")
	LabelSmoker:setText(self.m_myEquipTitle, "182074")
end

function CivilizationTimeLimitedView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationTimeLimitedView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationTimeLimitedView_ui:onClickBtnHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnHelp", pSender, event)
end

function CivilizationTimeLimitedView_ui:onClickBtnActive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnActive", pSender, event)
end

return CivilizationTimeLimitedView_ui

