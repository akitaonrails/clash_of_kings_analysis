----------------------------
-- Author: Elex
-- Date: 2024-05-11 Saturday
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
local BlindBoxMainNewBoxCell_ui = class("BlindBoxMainNewBoxCell_ui")

--#ui propertys


--#function
function BlindBoxMainNewBoxCell_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxMainNewBoxCell_ui.new()
	CustomUtility:LoadUi("BlindBoxMainNewBoxCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlindBoxMainNewBoxCell_ui:initLang()
end

function BlindBoxMainNewBoxCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxMainNewBoxCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxMainNewBoxCell_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

return BlindBoxMainNewBoxCell_ui

