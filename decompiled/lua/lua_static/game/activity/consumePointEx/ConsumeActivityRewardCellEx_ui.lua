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
local ConsumeActivityRewardCellEx_ui = class("ConsumeActivityRewardCellEx_ui")

--#ui propertys


--#function
function ConsumeActivityRewardCellEx_ui:create(owner, viewType, paramTable)
	local ret = ConsumeActivityRewardCellEx_ui.new()
	CustomUtility:LoadUi("ConsumeActivityRewardCellEx.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConsumeActivityRewardCellEx_ui:initLang()
end

function ConsumeActivityRewardCellEx_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConsumeActivityRewardCellEx_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ConsumeActivityRewardCellEx_ui

