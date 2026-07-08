----------------------------
-- Author: Elex
-- Date: 2025-06-03 Tuesday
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
local PropRecycBagCell_ui = class("PropRecycBagCell_ui")

--#ui propertys


--#function
function PropRecycBagCell_ui:create(owner, viewType, paramTable)
	local ret = PropRecycBagCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PropRecycBagCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PropRecycBagCell_ui:initLang()
end

function PropRecycBagCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropRecycBagCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PropRecycBagCell_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function PropRecycBagCell_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function PropRecycBagCell_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function PropRecycBagCell_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function PropRecycBagCell_ui:onClickFenJieBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFenJieBtnClick", pSender, event)
end

function PropRecycBagCell_ui:onClickDetailBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtnClick", pSender, event)
end

function PropRecycBagCell_ui:onClickJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJump", pSender, event)
end

function PropRecycBagCell_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function PropRecycBagCell_ui:onClickUseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtnClick", pSender, event)
end

function PropRecycBagCell_ui:onCellCommonBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCellCommonBtnClicked", pSender, event)
end

function PropRecycBagCell_ui:onCellHideBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCellHideBtnClicked", pSender, event)
end

return PropRecycBagCell_ui

