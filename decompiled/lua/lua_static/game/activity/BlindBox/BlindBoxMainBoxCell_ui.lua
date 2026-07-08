----------------------------
-- Author: Elex
-- Date: 2022-02-16 Wednesday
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
local BlindBoxMainBoxCell_ui = class("BlindBoxMainBoxCell_ui")

--#ui propertys


--#function
function BlindBoxMainBoxCell_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxMainBoxCell_ui.new()
	CustomUtility:LoadUi("BlindBoxMainBoxCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlindBoxMainBoxCell_ui:initLang()
end

function BlindBoxMainBoxCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxMainBoxCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxMainBoxCell_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

return BlindBoxMainBoxCell_ui

