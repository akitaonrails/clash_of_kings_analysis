----------------------------
-- Author: Elex
-- Date: 2022-10-26 Wednesday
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
local ThemeGuideDotDetail_ui = class("ThemeGuideDotDetail_ui")

--#ui propertys


--#function
function ThemeGuideDotDetail_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideDotDetail_ui.new()
	CustomUtility:DoRes(516, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideDotDetail.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideDotDetail_ui:initLang()
	LabelSmoker:setText(self.m_lblRwd, "52441224")
	LabelSmoker:setText(self.m_lblRwd2, "52441252")
	ButtonSmoker:setText(self.m_btnFight, "2000312")
	ButtonSmoker:setText(self.m_btnBack, "682655")
end

function ThemeGuideDotDetail_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideDotDetail_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuideDotDetail_ui:onClickFight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFight", pSender, event)
end

function ThemeGuideDotDetail_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return ThemeGuideDotDetail_ui

