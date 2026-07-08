----------------------------
-- Author: Elex
-- Date: 2021-06-18 Friday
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
local GameChessDownView_ui = class("GameChessDownView_ui")

--#ui propertys


--#function
function GameChessDownView_ui:create(owner, viewType, paramTable)
	local ret = GameChessDownView_ui.new()
	CustomUtility:LoadUi("GameChessDownView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GameChessDownView_ui:initLang()
	ButtonSmoker:setText(self.m_btnStartFight, "52052011")
end

function GameChessDownView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameChessDownView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GameChessDownView_ui:onClickStartFight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStartFight", pSender, event)
end

function GameChessDownView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return GameChessDownView_ui

