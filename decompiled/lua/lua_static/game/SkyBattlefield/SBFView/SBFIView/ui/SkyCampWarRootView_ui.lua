----------------------------
-- Author: Elex
-- Date: 2025-07-22 Tuesday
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
local SkyCampWarRootView_ui = class("SkyCampWarRootView_ui")

--#ui propertys


--#function
function SkyCampWarRootView_ui:create(owner, viewType, paramTable)
	local ret = SkyCampWarRootView_ui.new()
	CustomUtility:LoadUi("SkyCampWarRootView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCampWarRootView_ui:initLang()
end

function SkyCampWarRootView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCampWarRootView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCampWarRootView_ui:onClickBtnSetting(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSetting", pSender, event)
end

function SkyCampWarRootView_ui:openJoinAlliance(pSender, event)
	ButtonSmoker:forwardFunction(self, "openJoinAlliance", pSender, event)
end

function SkyCampWarRootView_ui:onClickResult(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResult", pSender, event)
end

function SkyCampWarRootView_ui:onClickTroop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroop", pSender, event)
end

function SkyCampWarRootView_ui:onClickTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab1", pSender, event)
end

function SkyCampWarRootView_ui:onClickTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab2", pSender, event)
end

function SkyCampWarRootView_ui:onClickTab3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab3", pSender, event)
end

function SkyCampWarRootView_ui:onClickTab4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab4", pSender, event)
end

return SkyCampWarRootView_ui

