----------------------------
-- Author: Elex
-- Date: 2021-05-17 Monday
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
local TroopsTranningScoreCell_ui = class("TroopsTranningScoreCell_ui")

--#ui propertys


--#function
function TroopsTranningScoreCell_ui:create(owner, viewType, paramTable)
	local ret = TroopsTranningScoreCell_ui.new()
	CustomUtility:LoadUi("TroopsTranningScoreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TroopsTranningScoreCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnGo, "9461549")
	ButtonSmoker:setText(self.m_btnDonate, "52052011")
end

function TroopsTranningScoreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TroopsTranningScoreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TroopsTranningScoreCell_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function TroopsTranningScoreCell_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

return TroopsTranningScoreCell_ui

