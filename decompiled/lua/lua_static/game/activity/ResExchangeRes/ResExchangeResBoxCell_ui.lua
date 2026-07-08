----------------------------
-- Author: Elex
-- Date: 2018-03-27 Tuesday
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
local ResExchangeResBoxCell_ui = class("ResExchangeResBoxCell_ui")

--#ui propertys


--#function
function ResExchangeResBoxCell_ui:create(owner, viewType)
	local ret = ResExchangeResBoxCell_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("ResExchangeResBoxCell.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ResExchangeResBoxCell_ui:initLang()
end

function ResExchangeResBoxCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ResExchangeResBoxCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ResExchangeResBoxCell_ui

