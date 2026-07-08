----------------------------
-- Author: Elex
-- Date: 2022-09-29 Thursday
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
local ThemeGuideFightMainView_ui = class("ThemeGuideFightMainView_ui")

--#ui propertys


--#function
function ThemeGuideFightMainView_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideFightMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideFightMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideFightMainView_ui:initLang()
	ButtonSmoker:setText(self.m_btnBack, "682655")
end

function ThemeGuideFightMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideFightMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuideFightMainView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return ThemeGuideFightMainView_ui

