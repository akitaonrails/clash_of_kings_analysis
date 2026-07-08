----------------------------
-- Author: Elex
-- Date: 2021-07-01 Thursday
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
local GameChessView_ui = class("GameChessView_ui")

--#ui propertys


--#function
function GameChessView_ui:create(owner, viewType, paramTable)
	local ret = GameChessView_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:LoadUi("GameChessView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GameChessView_ui:initLang()
	LabelSmoker:setText(self.m_lbState, "52045207")
	ButtonSmoker:setText(self.m_btnStartFight, "52045209")
	ButtonSmoker:setText(self.m_btntest, "138113")
end

function GameChessView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameChessView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GameChessView_ui:onClickStartFight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStartFight", pSender, event)
end

function GameChessView_ui:onClickDelete(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelete", pSender, event)
end

function GameChessView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function GameChessView_ui:onBtnNow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnNow", pSender, event)
end

function GameChessView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function GameChessView_ui:onClickkaiqi(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickkaiqi", pSender, event)
end

function GameChessView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function GameChessView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return GameChessView_ui

