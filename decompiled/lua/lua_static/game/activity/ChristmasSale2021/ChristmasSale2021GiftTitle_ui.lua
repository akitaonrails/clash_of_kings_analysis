----------------------------
-- Author: Elex
-- Date: 2021-12-06 Monday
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
local ChristmasSale2021GiftTitle_ui = class("ChristmasSale2021GiftTitle_ui")

--#ui propertys


--#function
function ChristmasSale2021GiftTitle_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSale2021GiftTitle_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("ChristmasSale2021GiftTitle.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSale2021GiftTitle_ui:initLang()
end

function ChristmasSale2021GiftTitle_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSale2021GiftTitle_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChristmasSale2021GiftTitle_ui

