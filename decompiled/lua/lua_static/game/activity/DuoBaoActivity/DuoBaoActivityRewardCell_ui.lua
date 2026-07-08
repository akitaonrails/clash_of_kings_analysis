----------------------------
-- Author: Elex
-- Date: 2019-01-11 Friday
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
local DuoBaoActivityRewardCell_ui = class("DuoBaoActivityRewardCell_ui")

--#ui propertys


--#function
function DuoBaoActivityRewardCell_ui:create(owner, viewType, paramTable)
	local ret = DuoBaoActivityRewardCell_ui.new()
	CustomUtility:LoadUi("DuoBaoActivityRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DuoBaoActivityRewardCell_ui:initLang()
end

function DuoBaoActivityRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DuoBaoActivityRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DuoBaoActivityRewardCell_ui

