----------------------------
-- Author: Elex
-- Date: 2024-06-24 Monday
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
local SkyCityTradeItemCell_ui = class("SkyCityTradeItemCell_ui")

--#ui propertys


--#function
function SkyCityTradeItemCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCityTradeItemCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyCityTradeItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityTradeItemCell_ui:initLang()
	ButtonSmoker:setText(self.m_okBtn, "101274")
end

function SkyCityTradeItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityTradeItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityTradeItemCell_ui:onClickUseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtnClick", pSender, event)
end

function SkyCityTradeItemCell_ui:onClickInfoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfoBtnClick", pSender, event)
end

function SkyCityTradeItemCell_ui:onClickOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOk", pSender, event)
end

return SkyCityTradeItemCell_ui

