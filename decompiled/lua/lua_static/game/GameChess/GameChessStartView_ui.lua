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
local GameChessStartView_ui = class("GameChessStartView_ui")

--#ui propertys


--#function
function GameChessStartView_ui:create(owner, viewType, paramTable)
	local ret = GameChessStartView_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("GameChessStartView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GameChessStartView_ui:initLang()
	LabelSmoker:setText(self.m_lbStart, "52045201")
	LabelSmoker:setText(self.m_pLabelTTF126, "52045202")
	LabelSmoker:setText(self.m_pLabelTTF128, "52045203")
end

function GameChessStartView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameChessStartView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GameChessStartView_ui:onClickBtnStart(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnStart", pSender, event)
end

function GameChessStartView_ui:onClickBtnShop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnShop", pSender, event)
end

function GameChessStartView_ui:onClickBtnSkin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSkin", pSender, event)
end

function GameChessStartView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return GameChessStartView_ui

