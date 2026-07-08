----------------------------
-- Author: Elex
-- Date: 2019-02-12 Tuesday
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
local WomensDayRwdDisplayCell_ui = class("WomensDayRwdDisplayCell_ui")

--#ui propertys


--#function
function WomensDayRwdDisplayCell_ui:create(owner, viewType, paramTable)
	local ret = WomensDayRwdDisplayCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WomensDayRwdDisplayCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WomensDayRwdDisplayCell_ui:initLang()
end

function WomensDayRwdDisplayCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WomensDayRwdDisplayCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WomensDayRwdDisplayCell_ui

