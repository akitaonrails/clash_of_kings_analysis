----------------------------
-- Author: Elex
-- Date: 2019-02-28 Thursday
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
local CivilizationTimeLimitedDesView_ui = class("CivilizationTimeLimitedDesView_ui")

--#ui propertys


--#function
function CivilizationTimeLimitedDesView_ui:create(owner, viewType, paramTable)
	local ret = CivilizationTimeLimitedDesView_ui.new()
	CustomUtility:LoadUi("CivilizationTimeLimitedDesView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationTimeLimitedDesView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "182107")
end

function CivilizationTimeLimitedDesView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationTimeLimitedDesView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationTimeLimitedDesView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return CivilizationTimeLimitedDesView_ui

