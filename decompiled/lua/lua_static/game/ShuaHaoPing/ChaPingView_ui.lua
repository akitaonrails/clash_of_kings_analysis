----------------------------
-- Author: Elex
-- Date: 2018-09-28 Friday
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
local ChaPingView_ui = class("ChaPingView_ui")

--#ui propertys


--#function
function ChaPingView_ui:create(owner, viewType, paramTable)
	local ret = ChaPingView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChaPingView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChaPingView_ui:initLang()
	ButtonSmoker:setText(self.m_okBtn, "180232")
end

function ChaPingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChaPingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChaPingView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

function ChaPingView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

return ChaPingView_ui

