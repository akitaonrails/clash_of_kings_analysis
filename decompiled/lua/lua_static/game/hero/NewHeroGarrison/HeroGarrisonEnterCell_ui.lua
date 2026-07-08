----------------------------
-- Author: Elex
-- Date: 2017-08-02 19:02:13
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
local HeroGarrisonEnterCell_ui = class("HeroGarrisonEnterCell_ui")

--#ui propertys


--#function
function HeroGarrisonEnterCell_ui:create(owner, viewType)
	local ret = HeroGarrisonEnterCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("HeroGarrisonEnterCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroGarrisonEnterCell_ui:initLang()
end

function HeroGarrisonEnterCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroGarrisonEnterCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroGarrisonEnterCell_ui

