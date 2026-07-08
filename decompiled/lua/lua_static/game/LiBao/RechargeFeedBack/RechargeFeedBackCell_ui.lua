----------------------------
-- Author: Elex
-- Date: 2018-03-12 Monday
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
local RechargeFeedBackCell_ui = class("RechargeFeedBackCell_ui")

--#ui propertys


--#function
function RechargeFeedBackCell_ui:create(owner, viewType)
	local ret = RechargeFeedBackCell_ui.new()
	CustomUtility:LoadUi("RechargeFeedBackCell.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RechargeFeedBackCell_ui:initLang()
end

function RechargeFeedBackCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeFeedBackCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RechargeFeedBackCell_ui

