----------------------------
-- Author: Elex
-- Date: 2020-03-06 Friday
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
local FestivalActWorldCupNode_ui = class("FestivalActWorldCupNode_ui")

--#ui propertys


--#function
function FestivalActWorldCupNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWorldCupNode_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FestivalActWorldCupNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActWorldCupNode_ui:initLang()
	ButtonSmoker:setText(self.m_btnCheckMarch, "670806")
	ButtonSmoker:setText(self.m_btn1, "670802")
	ButtonSmoker:setText(self.m_btn2, "670804")
end

function FestivalActWorldCupNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWorldCupNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWorldCupNode_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function FestivalActWorldCupNode_ui:onClickBtnCheckMarch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCheckMarch", pSender, event)
end

function FestivalActWorldCupNode_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function FestivalActWorldCupNode_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

return FestivalActWorldCupNode_ui

