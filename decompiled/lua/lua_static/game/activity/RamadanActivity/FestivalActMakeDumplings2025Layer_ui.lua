----------------------------
-- Author: Elex
-- Date: 2025-11-04 Tuesday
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
local FestivalActMakeDumplings2025Layer_ui = class("FestivalActMakeDumplings2025Layer_ui")

--#ui propertys


--#function
function FestivalActMakeDumplings2025Layer_ui:create(owner, viewType, paramTable)
	local ret = FestivalActMakeDumplings2025Layer_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActMakeDumplings2025Layer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActMakeDumplings2025Layer_ui:initLang()
	LabelSmoker:setText(self.m_tipsLbl, "681632")
	LabelSmoker:setText(self.m_ButtonName, "53119972")
	ButtonSmoker:setText(self.m_btnmake, "350198")
end

function FestivalActMakeDumplings2025Layer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActMakeDumplings2025Layer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActMakeDumplings2025Layer_ui:onClickMakeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMakeBtn", pSender, event)
end

function FestivalActMakeDumplings2025Layer_ui:onClickGetBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBoxBtn", pSender, event)
end

function FestivalActMakeDumplings2025Layer_ui:onBtnStoreClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnStoreClick1", pSender, event)
end

function FestivalActMakeDumplings2025Layer_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

return FestivalActMakeDumplings2025Layer_ui

