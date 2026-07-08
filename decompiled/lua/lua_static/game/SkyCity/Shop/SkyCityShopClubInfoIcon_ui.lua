----------------------------
-- Author: Elex
-- Date: 2024-03-19 Tuesday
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
local SkyCityShopClubInfoIcon_ui = class("SkyCityShopClubInfoIcon_ui")

--#ui propertys


--#function
function SkyCityShopClubInfoIcon_ui:create(owner, viewType, paramTable)
	local ret = SkyCityShopClubInfoIcon_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityShopClubInfoIcon.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityShopClubInfoIcon_ui:initLang()
end

function SkyCityShopClubInfoIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityShopClubInfoIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyCityShopClubInfoIcon_ui

