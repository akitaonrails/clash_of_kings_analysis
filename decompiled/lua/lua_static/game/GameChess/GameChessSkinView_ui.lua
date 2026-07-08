----------------------------
-- Author: Elex
-- Date: 2021-06-22 Tuesday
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
local GameChessSkinView_ui = class("GameChessSkinView_ui")

--#ui propertys


--#function
function GameChessSkinView_ui:create(owner, viewType, paramTable)
	local ret = GameChessSkinView_ui.new()
	CustomUtility:LoadUi("GameChessSkinView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GameChessSkinView_ui:initLang()
	ButtonSmoker:setText(self.m_pControlButton111, "52045203")
end

function GameChessSkinView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameChessSkinView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GameChessSkinView_ui:onClickBtnChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnChange", pSender, event)
end

function GameChessSkinView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function GameChessSkinView_ui:onClickBtnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock", pSender, event)
end

function GameChessSkinView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function GameChessSkinView_ui:onClickBtnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock", pSender, event)
end

function GameChessSkinView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function GameChessSkinView_ui:onClickBtnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock", pSender, event)
end

return GameChessSkinView_ui

