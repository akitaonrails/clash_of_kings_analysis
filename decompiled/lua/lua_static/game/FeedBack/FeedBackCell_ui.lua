----------------------------
-- Author: Elex
-- Date: 2018-03-02 Friday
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
local FeedBackCell_ui = class("FeedBackCell_ui")

--#ui propertys


--#function
function FeedBackCell_ui:create(owner, viewType)
	local ret = FeedBackCell_ui.new()
	CustomUtility:LoadUi("FeedBackCell.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FeedBackCell_ui:initLang()
end

function FeedBackCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FeedBackCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FeedBackCell_ui

