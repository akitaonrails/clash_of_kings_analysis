----------------------------
-- Author: Elex
-- Date: 2026-03-25 Wednesday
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
local AllianceWarView_ui = class("AllianceWarView_ui")

--#ui propertys


--#function
function AllianceWarView_ui:create(owner, viewType, paramTable)
	local ret = AllianceWarView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AllianceWarView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceWarView_ui:initLang()
end

function AllianceWarView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceWarView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceWarView_ui:openJoinAlliance(pSender, event)
	ButtonSmoker:forwardFunction(self, "openJoinAlliance", pSender, event)
end

function AllianceWarView_ui:onClickResult(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResult", pSender, event)
end

function AllianceWarView_ui:onClickTroop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroop", pSender, event)
end

function AllianceWarView_ui:onClickAutoJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAutoJoin", pSender, event)
end

function AllianceWarView_ui:onClickTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab1", pSender, event)
end

function AllianceWarView_ui:onClickTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab2", pSender, event)
end

function AllianceWarView_ui:onClickTab3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab3", pSender, event)
end

function AllianceWarView_ui:onClickTab4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab4", pSender, event)
end

function AllianceWarView_ui:onClickBtnSetting(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSetting", pSender, event)
end

return AllianceWarView_ui

