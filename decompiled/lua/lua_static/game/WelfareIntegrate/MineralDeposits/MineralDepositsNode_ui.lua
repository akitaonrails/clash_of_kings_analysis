----------------------------
-- Author: Elex
-- Date: 2022-08-11 Thursday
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
local MineralDepositsNode_ui = class("MineralDepositsNode_ui")

--#ui propertys


--#function
function MineralDepositsNode_ui:create(owner, viewType, paramTable)
	local ret = MineralDepositsNode_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("MineralDepositsNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MineralDepositsNode_ui:initLang()
	ButtonSmoker:setText(self.m_btn1, "52247543")
	ButtonSmoker:setText(self.m_btn2, "52247544")
end

function MineralDepositsNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MineralDepositsNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MineralDepositsNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function MineralDepositsNode_ui:onClickCollect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCollect", pSender, event)
end

function MineralDepositsNode_ui:onClickUsed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUsed", pSender, event)
end

function MineralDepositsNode_ui:onClickGetBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBoxBtn", pSender, event)
end

return MineralDepositsNode_ui

