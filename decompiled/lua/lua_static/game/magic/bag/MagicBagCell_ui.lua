----------------------------
-- Author: Elex
-- Date: 2018-08-27 Monday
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
local MagicBagCell_ui = class("MagicBagCell_ui")

--#ui propertys


--#function
function MagicBagCell_ui:create(owner, viewType, paramTable)
	local ret = MagicBagCell_ui.new()
	CustomUtility:LoadUi("MagicBagCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicBagCell_ui:initLang()
	ButtonSmoker:setText(self.m_useBtn, "102137")
end

function MagicBagCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicBagCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicBagCell_ui:onClickUseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtnClick", pSender, event)
end

return MagicBagCell_ui

