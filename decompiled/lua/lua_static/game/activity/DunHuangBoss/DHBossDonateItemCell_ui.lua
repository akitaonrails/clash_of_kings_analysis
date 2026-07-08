----------------------------
-- Author: Elex
-- Date: 2022-08-29 Monday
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
local DHBossDonateItemCell_ui = class("DHBossDonateItemCell_ui")

--#ui propertys


--#function
function DHBossDonateItemCell_ui:create(owner, viewType, paramTable)
	local ret = DHBossDonateItemCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DHBossDonateItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DHBossDonateItemCell_ui:initLang()
end

function DHBossDonateItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DHBossDonateItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DHBossDonateItemCell_ui

