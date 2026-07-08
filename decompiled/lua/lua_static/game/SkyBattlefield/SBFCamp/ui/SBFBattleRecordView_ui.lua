----------------------------
-- Author: Elex
-- Date: 2024-07-18 Thursday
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
local SBFBattleRecordView_ui = class("SBFBattleRecordView_ui")

--#ui propertys


--#function
function SBFBattleRecordView_ui:create(owner, viewType, paramTable)
	local ret = SBFBattleRecordView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFBattleRecordView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBattleRecordView_ui:initLang()
end

function SBFBattleRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBattleRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBattleRecordView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFBattleRecordView_ui:onSwitchBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitchBtnClick", pSender, event)
end

return SBFBattleRecordView_ui

