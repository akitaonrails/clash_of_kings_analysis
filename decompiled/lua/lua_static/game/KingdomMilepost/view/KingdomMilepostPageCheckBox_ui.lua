----------------------------
-- Author: Elex
-- Date: 2022-07-04 Monday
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
local KingdomMilepostPageCheckBox_ui = class("KingdomMilepostPageCheckBox_ui")

--#ui propertys


--#function
function KingdomMilepostPageCheckBox_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostPageCheckBox_ui.new()
	CustomUtility:LoadUi("KingdomMilepostPageCheckBox.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomMilepostPageCheckBox_ui:initLang()
end

function KingdomMilepostPageCheckBox_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostPageCheckBox_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingdomMilepostPageCheckBox_ui

