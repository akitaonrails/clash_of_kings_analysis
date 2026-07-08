----------------------------
-- Author: Elex
-- Date: 2024-03-04 Monday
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
local FestivalActMakeDumplingsLayer_ui = class("FestivalActMakeDumplingsLayer_ui")

--#ui propertys


--#function
function FestivalActMakeDumplingsLayer_ui:create(owner, viewType, paramTable)
	local ret = FestivalActMakeDumplingsLayer_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActMakeDumplingsLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActMakeDumplingsLayer_ui:initLang()
	LabelSmoker:setText(self.m_tipsLbl, "681632")
	LabelSmoker:setText(self.m_tipsLbl2, "681633")
	ButtonSmoker:setText(self.m_btnmake, "350198")
end

function FestivalActMakeDumplingsLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActMakeDumplingsLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActMakeDumplingsLayer_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onBtnRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRankClick", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onBtnStoreClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnStoreClick", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onBtnStoreClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnStoreClick1", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onClickMakeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMakeBtn", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onClickGetBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBoxBtn", pSender, event)
end

function FestivalActMakeDumplingsLayer_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

return FestivalActMakeDumplingsLayer_ui

