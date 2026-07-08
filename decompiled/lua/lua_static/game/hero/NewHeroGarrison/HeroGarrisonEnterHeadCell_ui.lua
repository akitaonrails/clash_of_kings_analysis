----------------------------
-- Author: Elex
-- Date: 2024-06-11 Tuesday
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
local HeroGarrisonEnterHeadCell_ui = class("HeroGarrisonEnterHeadCell_ui")

--#ui propertys


--#function
function HeroGarrisonEnterHeadCell_ui:create(owner, viewType, paramTable)
	local ret = HeroGarrisonEnterHeadCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroGarrisonEnterHeadCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroGarrisonEnterHeadCell_ui:initLang()
end

function HeroGarrisonEnterHeadCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroGarrisonEnterHeadCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroGarrisonEnterHeadCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return HeroGarrisonEnterHeadCell_ui

