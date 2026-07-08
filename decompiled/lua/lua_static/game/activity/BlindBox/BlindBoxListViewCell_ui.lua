----------------------------
-- Author: Elex
-- Date: 2024-06-05 Wednesday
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
local BlindBoxListViewCell_ui = class("BlindBoxListViewCell_ui")

--#ui propertys


--#function
function BlindBoxListViewCell_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxListViewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BlindBoxListViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlindBoxListViewCell_ui:initLang()
	LabelSmoker:setText(self.m_lbBtn, "52691505")
end

function BlindBoxListViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxListViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxListViewCell_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

return BlindBoxListViewCell_ui

