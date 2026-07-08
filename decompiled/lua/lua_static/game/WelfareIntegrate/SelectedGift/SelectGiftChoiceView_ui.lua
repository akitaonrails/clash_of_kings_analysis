----------------------------
-- Author: Elex
-- Date: 2026-05-11 Monday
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
local SelectGiftChoiceView_ui = class("SelectGiftChoiceView_ui")

--#ui propertys


--#function
function SelectGiftChoiceView_ui:create(owner, viewType, paramTable)
	local ret = SelectGiftChoiceView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SelectGiftChoiceView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SelectGiftChoiceView_ui:initLang()
end

function SelectGiftChoiceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SelectGiftChoiceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SelectGiftChoiceView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function SelectGiftChoiceView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return SelectGiftChoiceView_ui

