----------------------------
-- Author: Elex
-- Date: 2018-03-29 Thursday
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
local ResExchangeResCell_ui = class("ResExchangeResCell_ui")

--#ui propertys


--#function
function ResExchangeResCell_ui:create(owner, viewType)
	local ret = ResExchangeResCell_ui.new()
	CustomUtility:LoadUi("ResExchangeResCell.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ResExchangeResCell_ui:initLang()
end

function ResExchangeResCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ResExchangeResCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ResExchangeResCell_ui:onButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButton1Click", pSender, event)
end

function ResExchangeResCell_ui:onButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButton2Click", pSender, event)
end

return ResExchangeResCell_ui

