----------------------------
-- Author: Elex
-- Date: 2019-08-08 Thursday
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
local AlchemyHouseUseToolCell_ui = class("AlchemyHouseUseToolCell_ui")

--#ui propertys


--#function
function AlchemyHouseUseToolCell_ui:create(owner, viewType, paramTable)
	local ret = AlchemyHouseUseToolCell_ui.new()
	CustomUtility:LoadUi("AlchemyHouseUseToolCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlchemyHouseUseToolCell_ui:initLang()
	ButtonSmoker:setText(self.m_useBtn, "108590")
	ButtonSmoker:setText(self.m_moreBtn, "102153")
end

function AlchemyHouseUseToolCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyHouseUseToolCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyHouseUseToolCell_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function AlchemyHouseUseToolCell_ui:onClickMoreBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMoreBtn", pSender, event)
end

return AlchemyHouseUseToolCell_ui

