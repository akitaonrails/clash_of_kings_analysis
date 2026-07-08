----------------------------
-- Author: Elex
-- Date: 2019-04-29 Monday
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
local ChapterCellEx_ui = class("ChapterCellEx_ui")

--#ui propertys


--#function
function ChapterCellEx_ui:create(owner, viewType, paramTable)
	local ret = ChapterCellEx_ui.new()
	CustomUtility:LoadUi("ChapterCellEx.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChapterCellEx_ui:initLang()
	LabelSmoker:setText(self.m_labelReceived, "168524")
	ButtonSmoker:setText(self.m_btnGet, "168522")
	ButtonSmoker:setText(self.m_btnGo, "168523")
end

function ChapterCellEx_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterCellEx_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChapterCellEx_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function ChapterCellEx_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

return ChapterCellEx_ui

