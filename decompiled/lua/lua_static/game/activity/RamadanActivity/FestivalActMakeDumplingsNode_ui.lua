----------------------------
-- Author: Elex
-- Date: 2020-02-20 Thursday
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
local FestivalActMakeDumplingsNode_ui = class("FestivalActMakeDumplingsNode_ui")

--#ui propertys


--#function
function FestivalActMakeDumplingsNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActMakeDumplingsNode_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FestivalActMakeDumplingsNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActMakeDumplingsNode_ui:initLang()
	LabelSmoker:setText(self.m_tipsLbl2, "681633")
	LabelSmoker:setText(self.m_tipsLbl, "681632")
	ButtonSmoker:setText(self.m_btnTool1, "105086")
	ButtonSmoker:setText(self.m_btnTool2, "105086")
	ButtonSmoker:setText(self.m_btnTool3, "105086")
	ButtonSmoker:setText(self.m_btnmake, "350198")
end

function FestivalActMakeDumplingsNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActMakeDumplingsNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActMakeDumplingsNode_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onBtnStoreClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnStoreClick", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onClickMakeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMakeBtn", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onBtnRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRankClick", pSender, event)
end

function FestivalActMakeDumplingsNode_ui:onClickGetBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBoxBtn", pSender, event)
end

return FestivalActMakeDumplingsNode_ui

