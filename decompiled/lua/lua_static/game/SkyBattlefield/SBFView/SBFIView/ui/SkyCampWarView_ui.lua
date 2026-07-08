----------------------------
-- Author: Elex
-- Date: 2024-03-05 Tuesday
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
local SkyCampWarView_ui = class("SkyCampWarView_ui")

--#ui propertys


--#function
function SkyCampWarView_ui:create(owner, viewType, paramTable)
	local ret = SkyCampWarView_ui.new()
	CustomUtility:LoadUi("SkyCampWarView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCampWarView_ui:initLang()
end

function SkyCampWarView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCampWarView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCampWarView_ui:onClickBtnSetting(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSetting", pSender, event)
end

function SkyCampWarView_ui:openJoinAlliance(pSender, event)
	ButtonSmoker:forwardFunction(self, "openJoinAlliance", pSender, event)
end

function SkyCampWarView_ui:onClickResult(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResult", pSender, event)
end

function SkyCampWarView_ui:onClickTroop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroop", pSender, event)
end

function SkyCampWarView_ui:onClickTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab1", pSender, event)
end

function SkyCampWarView_ui:onClickTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab2", pSender, event)
end

function SkyCampWarView_ui:onClickTab3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab3", pSender, event)
end

function SkyCampWarView_ui:onClickTab4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab4", pSender, event)
end

return SkyCampWarView_ui

