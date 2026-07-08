----------------------------
-- Author: Elex
-- Date: 2019-06-03 Monday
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
local NationalWarKingPrizeView_ui = class("NationalWarKingPrizeView_ui")

--#ui propertys


--#function
function NationalWarKingPrizeView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarKingPrizeView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("NationalWarKingPrizeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarKingPrizeView_ui:initLang()
end

function NationalWarKingPrizeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarKingPrizeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NationalWarKingPrizeView_ui

