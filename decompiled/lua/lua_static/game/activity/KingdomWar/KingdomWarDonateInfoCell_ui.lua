----------------------------
-- Author: Elex
-- Date: 2019-03-22 Friday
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
local KingdomWarDonateInfoCell_ui = class("KingdomWarDonateInfoCell_ui")

--#ui propertys


--#function
function KingdomWarDonateInfoCell_ui:create(owner, viewType, paramTable)
	local ret = KingdomWarDonateInfoCell_ui.new()
	CustomUtility:LoadUi("KingdomWarDonateInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomWarDonateInfoCell_ui:initLang()
end

function KingdomWarDonateInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomWarDonateInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingdomWarDonateInfoCell_ui

