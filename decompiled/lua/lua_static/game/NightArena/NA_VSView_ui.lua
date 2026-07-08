----------------------------
-- Author: Elex
-- Date: 2022-01-27 Thursday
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
local NA_VSView_ui = class("NA_VSView_ui")

--#ui propertys


--#function
function NA_VSView_ui:create(owner, viewType, paramTable)
	local ret = NA_VSView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NA_VSView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NA_VSView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52045457")
	LabelSmoker:setText(self.m_pLabelTTF10, "52045458")
	LabelSmoker:setText(self.m_pLabelTTF12, "52045460")
	LabelSmoker:setText(self.m_pLabelTTF13, "52045461")
	LabelSmoker:setText(self.m_pLabelTTF15, "52045462")
	LabelSmoker:setText(self.m_pLabelTTF16, "52045459")
end

function NA_VSView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NA_VSView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NA_VSView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return NA_VSView_ui

