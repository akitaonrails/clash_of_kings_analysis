----------------------------
-- Author: Elex
-- Date: 2019-07-29 Monday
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
local Glory6StrengthenExpCell_ui = class("Glory6StrengthenExpCell_ui")

--#ui propertys


--#function
function Glory6StrengthenExpCell_ui:create(owner, viewType, paramTable)
	local ret = Glory6StrengthenExpCell_ui.new()
	CustomUtility:LoadUi("Glory6StrengthenExpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6StrengthenExpCell_ui:initLang()
	ButtonSmoker:setText(self.m_useBtn, "108590")
	ButtonSmoker:setText(self.m_moreBtn, "102153")
end

function Glory6StrengthenExpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6StrengthenExpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6StrengthenExpCell_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function Glory6StrengthenExpCell_ui:onClickMoreBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMoreBtn", pSender, event)
end

return Glory6StrengthenExpCell_ui

