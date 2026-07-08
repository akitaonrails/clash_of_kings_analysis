----------------------------
-- Author: Elex
-- Date: 2021-05-12 Wednesday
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
local S4LotView_ui = class("S4LotView_ui")

--#ui propertys


--#function
function S4LotView_ui:create(owner, viewType, paramTable)
	local ret = S4LotView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4LotView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4LotView_ui:initLang()
end

function S4LotView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4LotView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return S4LotView_ui

